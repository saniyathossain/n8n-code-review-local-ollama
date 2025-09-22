#!/bin/bash

# 🚀 Smart Workflow Import Script
set -e

echo "🚀 Smart Code Review Workflow Import"
echo "=================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Configuration
BASE_URL="http://localhost:5678"
WORKFLOW_FILE="workflow.json"
ENV_FILE="../../docker/.envs/n8n.env"

# Load credentials from environment file
if [ -f "$ENV_FILE" ]; then
    echo -e "${BLUE}ℹ️  Loading credentials from $ENV_FILE${NC}"
    export $(grep -E '^N8N_EMAIL|^N8N_PASSWORD' "$ENV_FILE" | xargs)
else
    echo -e "${RED}❌ Error: Environment file not found: $ENV_FILE${NC}"
    exit 1
fi

# Verify credentials are loaded
if [ -z "$N8N_EMAIL" ] || [ -z "$N8N_PASSWORD" ]; then
    echo -e "${RED}❌ Error: N8N_EMAIL or N8N_PASSWORD not found in environment file${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Credentials loaded: $N8N_EMAIL${NC}"

# Function to check service health
check_n8n_health() {
    echo -e "${BLUE}🔍 Checking n8n health...${NC}"
    if curl -sf "$BASE_URL/health" > /dev/null; then
        echo -e "${GREEN}✅ n8n is running${NC}"
    else
        echo -e "${RED}❌ n8n is not accessible at $BASE_URL${NC}"
        exit 1
    fi
}

# Function to authenticate
authenticate() {
    echo -e "${BLUE}🔑 Authenticating with n8n...${NC}"

    # Login and save session cookie
    response=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/rest/login" \
        -H "Content-Type: application/json" \
        -d "{
            \"emailOrLdapLoginId\": \"$N8N_EMAIL\",
            \"password\": \"$N8N_PASSWORD\"
        }" \
        -c "session.txt")

    # Split response and status code
    http_code=$(echo "$response" | tail -n1)
    response_body=$(echo "$response" | sed '$d')

    if [ "$http_code" -eq 200 ]; then
        echo -e "${GREEN}✅ Authentication successful${NC}"

        # Extract user info
        user_email=$(echo "$response_body" | grep -o '"email":"[^"]*"' | cut -d'"' -f4)
        echo "   User: $user_email"
    else
        echo -e "${RED}❌ Authentication failed (HTTP $http_code)${NC}"
        echo "Response: $response_body"
        cleanup
        exit 1
    fi
}

# Function to clean existing workflows
clean_existing_workflows() {
    echo -e "${BLUE}🧹 Cleaning existing workflows...${NC}"

    # Get list of existing workflows
    response=$(curl -s -w "\n%{http_code}" -X GET "$BASE_URL/rest/workflows" \
        -H "Content-Type: application/json" \
        -b "session.txt")

    http_code=$(echo "$response" | tail -n1)
    response_body=$(echo "$response" | sed '$d')

    if [ "$http_code" -eq 200 ]; then
        # Extract workflow IDs and names (looking for old code review workflows)
        workflow_ids=$(echo "$response_body" | grep -o '"id":"[^"]*"' | cut -d'"' -f4)
        workflow_names=$(echo "$response_body" | grep -o '"name":"[^"]*"' | cut -d'"' -f4)

        # Combine IDs and names for processing
        temp_file=$(mktemp)
        echo "$response_body" | jq -r '.data[]? | select(.name | test("(?i)(code.?review|github.?analysis|repository.?analyzer|ai.?review)")) | "\(.id)|\(.name)"' 2>/dev/null > "$temp_file" || {
            # Fallback if jq is not available
            echo "$response_body" | grep -E '"(id|name)":"[^"]*"' | sed 'N;s/.*"id":"\([^"]*\)".*"name":"\([^"]*\)".*/\1|\2/' | grep -i -E "(code.*review|github.*analysis|repository.*analyzer|ai.*review)" > "$temp_file"
        }

        removed_count=0
        while IFS='|' read -r workflow_id workflow_name; do
            if [ -n "$workflow_id" ] && [ -n "$workflow_name" ]; then
                echo "   Removing: $workflow_name (ID: $workflow_id)"

                delete_response=$(curl -s -w "\n%{http_code}" -X DELETE "$BASE_URL/rest/workflows/$workflow_id" \
                    -H "Content-Type: application/json" \
                    -b "session.txt")

                delete_code=$(echo "$delete_response" | tail -n1)

                if [ "$delete_code" -eq 200 ]; then
                    echo "     ✅ Removed successfully"
                    removed_count=$((removed_count + 1))
                else
                    echo "     ⚠️  Failed to remove (may not exist)"
                fi
            fi
        done < "$temp_file"

        rm "$temp_file"

        if [ "$removed_count" -gt 0 ]; then
            echo -e "${GREEN}✅ Cleaned $removed_count old workflow(s)${NC}"
        else
            echo -e "${YELLOW}ℹ️  No old code review workflows found to clean${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️  Could not fetch existing workflows (HTTP $http_code)${NC}"
        echo "   Continuing with import..."
    fi
}

# Function to import the smart workflow
import_smart_workflow() {
    echo -e "${BLUE}📁 Importing Smart Code Review Workflow...${NC}"

    if [ ! -f "$WORKFLOW_FILE" ]; then
        echo -e "${RED}❌ Workflow file not found: $WORKFLOW_FILE${NC}"
        return 1
    fi

    # Read workflow JSON and ensure it's active
    workflow_json=$(cat "$WORKFLOW_FILE" | sed 's/"active": false/"active": true/')

    # Import workflow via API
    response=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/rest/workflows" \
        -H "Content-Type: application/json" \
        -d "$workflow_json" \
        -b "session.txt")

    http_code=$(echo "$response" | tail -n1)
    response_body=$(echo "$response" | sed '$d')

    if [ "$http_code" -eq 200 ] || [ "$http_code" -eq 201 ]; then
        echo -e "${GREEN}✅ Successfully imported Smart Code Review Workflow${NC}"

        # Extract workflow ID
        workflow_id=$(echo "$response_body" | grep -o '"id":"[^"]*"' | head -1 | cut -d'"' -f4)

        if [ -n "$workflow_id" ]; then
            echo "   Workflow ID: $workflow_id"
            echo "   Status: Active and ready to use"
        fi

        return 0
    else
        echo -e "${RED}❌ Failed to import workflow (HTTP $http_code)${NC}"
        echo "Error: $(echo "$response_body" | head -c 200)..."
        return 1
    fi
}

# Function to test the webhook
test_webhook() {
    echo -e "${BLUE}🧪 Testing webhook endpoint...${NC}"

    # Wait longer for webhook registration
    echo "   Waiting for webhook registration..."
    sleep 10

    # Test simple mode with retry
    for i in {1..3}; do
        echo "   Attempt $i/3..."
        response=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/webhook/code-review" \
            -H "Content-Type: application/json" \
            -d '{
                "mode": "simple",
                "github_url": "https://github.com/microsoft/vscode",
                "focus": "TypeScript quality"
            }')

        http_code=$(echo "$response" | tail -n1)

        if [ "$http_code" -eq 200 ]; then
            echo -e "${GREEN}✅ Webhook is working!${NC}"
            echo "   Endpoint: $BASE_URL/webhook/code-review"
            return 0
        elif [ "$http_code" -eq 404 ]; then
            echo -e "${YELLOW}   ⚠️  Webhook not ready yet (attempt $i/3)${NC}"
            if [ $i -lt 3 ]; then
                sleep 5
            fi
        else
            echo -e "${RED}   ❌ Unexpected error (HTTP $http_code)${NC}"
            echo "   Response: $(echo "$response" | sed '$d' | head -c 100)..."
            break
        fi
    done

    echo -e "${YELLOW}⚠️  Webhook not ready yet (this is normal)${NC}"
    echo "   You may need to activate the workflow manually in n8n UI"
}

# Function to cleanup
cleanup() {
    echo -e "${BLUE}🧹 Cleaning up...${NC}"
    if [ -f "session.txt" ]; then
        rm "session.txt"
        echo "   Session cookie removed"
    fi
}

# Function to show usage instructions
show_usage() {
    echo -e "${YELLOW}📋 Usage Instructions:${NC}"
    echo ""
    echo "After successful import, you can test the system:"
    echo ""
    echo -e "${BLUE}Simple Mode:${NC}"
    echo "curl -X POST $BASE_URL/webhook/code-review \\"
    echo '  -H "Content-Type: application/json" \'
    echo '  -d '"'"'{'
    echo '    "mode": "simple",'
    echo '    "github_url": "https://github.com/facebook/react",'
    echo '    "focus": "React patterns and performance"'
    echo '  }'"'"
    echo ""
    echo -e "${BLUE}Advanced Mode:${NC}"
    echo "curl -X POST $BASE_URL/webhook/code-review \\"
    echo '  -H "Content-Type: application/json" \'
    echo '  -d '"'"'{'
    echo '    "mode": "advanced",'
    echo '    "github_url": "https://github.com/torvalds/linux",'
    echo '    "excel_export": true,'
    echo '    "questions": [{"id": "q1", "text": "Security?", "weight": 50}],'
    echo '    "criteria": [{"name": "Security", "weight": 100, "max_score": 10}]'
    echo '  }'"'"
    echo ""
}

# Main execution
main() {
    # Check if workflow file exists
    if [ ! -f "$WORKFLOW_FILE" ]; then
        echo -e "${RED}❌ Smart workflow file not found: $WORKFLOW_FILE${NC}"
        echo "Please ensure the file exists in the current directory."
        exit 1
    fi

    # Set trap for cleanup on exit
    trap cleanup EXIT

    # Execute steps
    check_n8n_health
    authenticate
    clean_existing_workflows
    import_smart_workflow
    test_webhook
    show_usage

    echo ""
    echo -e "${GREEN}🎉 Smart Code Review System is ready!${NC}"
    echo ""
    echo -e "${BLUE}💡 Next Steps:${NC}"
    echo "1. Open n8n UI: $BASE_URL"
    echo "2. Verify 'Smart Code Review System' workflow is active"
    echo "3. Test with the curl commands above"
    echo "4. Start reviewing GitHub repositories!"
    echo ""
}

# Handle script arguments
case "${1:-}" in
    "help"|"-h"|"--help")
        echo "Usage: $0 [help]"
        echo ""
        echo "This script imports the Smart Code Review workflow to n8n."
        echo ""
        echo "Prerequisites:"
        echo "1. Set environment variables:"
        echo "   export N8N_EMAIL=\"your-email@domain.com\""
        echo "   export N8N_PASSWORD=\"your-secure-password\""
        echo ""
        echo "2. Ensure n8n is running on $BASE_URL"
        echo ""
        echo "3. Ensure smart-workflow.json exists in current directory"
        ;;
    *)
        main
        ;;
esac