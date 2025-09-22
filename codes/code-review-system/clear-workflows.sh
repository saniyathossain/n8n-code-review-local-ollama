#!/bin/bash
set -e

# Minimal n8n workflow cleanup script
ENV_FILE="../../docker/.envs/n8n.env"
if [ ! -f "$ENV_FILE" ]; then
    echo "❌ ENV file not found: $ENV_FILE"
fi
export $(grep -E '^N8N_EMAIL|^N8N_PASSWORD' "$ENV_FILE" | xargs)
BASE_URL="http://localhost:5678"
echo "🧹 Clearing all n8n workflows..."

# Authenticate and store session
curl -s -c /tmp/n8n_session.txt -X POST "$BASE_URL/rest/login" \
    -H "Content-Type: application/json" \
    -d '{"emailOrLdapLoginId":"'$N8N_EMAIL'","password":"'$N8N_PASSWORD'"}' > /dev/null
# Get all workflow IDs
WORKFLOW_IDS=$(curl -s -b /tmp/n8n_session.txt "$BASE_URL/rest/workflows" | grep -o '"id":"[^"]*"' | cut -d':' -f2 | tr -d '"')

if [ -z "$WORKFLOW_IDS" ]; then
    echo "✅ No workflows to delete."
    exit 0
fi
# Delete each workflow
for ID in $WORKFLOW_IDS; do
    echo "Deleting workflow: $ID"
    curl -s -b /tmp/n8n_session.txt -X DELETE "$BASE_URL/rest/workflows/$ID" > /dev/null
done

echo "✅ All workflows deleted."
#!/bin/bash#!/bin/bash#!/bin/bash# Main execution



# Simple workflow cleanup script

set -e

set -eauthenticate

echo "🧹 Clearing All n8n Workflows"

echo "============================="



# Load environmentecho "🧹 Clearing All n8n Workflows"# Clear All Workflows Scriptecho ""

ENV_FILE="../../docker/.envs/n8n.env"

if [ -f "$ENV_FILE" ]; thenecho "============================="

    export $(grep -E '^N8N_EMAIL|^N8N_PASSWORD' "$ENV_FILE" | xargs)

fiset -eclear_all_workflows



# Authenticate and get workflowsBASE_URL="http://localhost:5678"

echo "🔑 Authenticating with n8n..."

curl -s -c /tmp/n8n_session.txt -X POST "http://localhost:5678/rest/login" \ENV_FILE="../../docker/.envs/n8n.env"echo ""

  -H "Content-Type: application/json" \

  -d "{\"emailOrLdapLoginId\":\"$N8N_EMAIL\",\"password\":\"$N8N_PASSWORD\"}" > /dev/null



echo "✅ Authentication successful"RED='\033[0;31m'echo "🧹 Clearing All n8n Workflows"echo -e "${GREEN}🎉 Workflow cleanup completed!${NC}"



# Get and process workflowsGREEN='\033[0;32m'

echo "🗑️  Getting and deleting workflows..."

WORKFLOWS=$(curl -s -b /tmp/n8n_session.txt "http://localhost:5678/rest/workflows")YELLOW='\033[1;33m'echo "============================="



if echo "$WORKFLOWS" | grep -q '"data"'; thenBLUE='\033[0;34m'

    echo "$WORKFLOWS" | jq -r '.data[] | "\(.id)|\(.name)"' | while IFS='|' read -r id name; do

        if [ -n "$id" ] && [ -n "$name" ]; thenNC='\033[0m'# Cleanup

            echo "   Deactivating: $name (ID: $id)"

            curl -s -b /tmp/n8n_session.txt -X PATCH "http://localhost:5678/rest/workflows/$id/activate" \

                -H "Content-Type: application/json" -d '{"active": false}' > /dev/null

            sleep 1if [ -f "$ENV_FILE" ]; then# Configurationrm -f /tmp/n8n_session.txt

            echo "   ⚠️  Deactivated: $name"

        fi    echo -e "${BLUE}ℹ️  Loading credentials from $ENV_FILE${NC}"

    done

else    export $(grep -E '^N8N_EMAIL|^N8N_PASSWORD' "$ENV_FILE" | xargs)BASE_URL="http://localhost:5678"

    echo "⚠️  No workflows found"

fielse



echo ""    echo -e "${RED}❌ Error: Environment file not found: $ENV_FILE${NC}"ENV_FILE="../../docker/.envs/n8n.env"# Function to clear all workflows

echo "🎉 Workflow cleanup completed!"

echo "💡 Note: Workflows were deactivated. Delete manually in UI if needed."    exit 1



# Cleanupficlear_all_workflows() {

rm -f /tmp/n8n_session.txt


authenticate() {# Colors    echo -e "${BLUE}🗑️  Clearing all workflows...${NC}"

    echo -e "${BLUE}🔑 Authenticating with n8n...${NC}"

    RESPONSE=$(curl -s -c /tmp/n8n_session.txt -X POST "$BASE_URL/rest/login" \RED='\033[0;31m'

        -H "Content-Type: application/json" \

        -d "{\"emailOrLdapLoginId\":\"$N8N_EMAIL\",\"password\":\"$N8N_PASSWORD\"}")GREEN='\033[0;32m'    WORKFLOWS=$(curl -s -b /tmp/n8n_session.txt "$BASE_URL/rest/workflows")



    if echo "$RESPONSE" | grep -q "\"id\""; thenYELLOW='\033[1;33m'

        echo -e "${GREEN}✅ Authentication successful${NC}"

        return 0BLUE='\033[0;34m'    if echo "$WORKFLOWS" | grep -q "\"data\""; then

    else

        echo -e "${RED}❌ Authentication failed${NC}"NC='\033[0m'        # Extract workflow IDs and names

        exit 1

    fi        echo "$WORKFLOWS" | jq -r '.data[] | "\(.id)|\(.name)"' | while IFS='|' read -r id name; do

}

# Load credentials            if [ -n "$id" ] && [ -n "$name" ]; then

delete_workflow() {

    local workflow_id=$1if [ -f "$ENV_FILE" ]; then                delete_workflow "$id" "$name"

    local workflow_name=$2

    echo -e "${YELLOW}   Deleting: $workflow_name (ID: $workflow_id)${NC}"    echo -e "${BLUE}ℹ️  Loading credentials from $ENV_FILE${NC}"            fi



    curl -s -b /tmp/n8n_session.txt -X PATCH "$BASE_URL/rest/workflows/$workflow_id/activate" \    export $(grep -E '^N8N_EMAIL|^N8N_PASSWORD' "$ENV_FILE" | xargs)        done

        -H "Content-Type: application/json" -d '{"active": false}' > /dev/null

    else    else

    sleep 1

        echo -e "${RED}❌ Error: Environment file not found: $ENV_FILE${NC}"        echo -e "${YELLOW}⚠️  No workflows found${NC}"

    RESPONSE=$(curl -s -b /tmp/n8n_session.txt -X DELETE "$BASE_URL/rest/workflows/$workflow_id")

        exit 1    fi

    if echo "$RESPONSE" | grep -q "success" || [ -z "$RESPONSE" ]; then

        echo -e "${GREEN}     ✅ Successfully deleted${NC}"fi}

    else

        echo -e "${YELLOW}     ⚠️  Deactivated (manual deletion may be needed)${NC}"

    fi

}# Function to authenticate# Main execution



clear_all_workflows() {authenticate() {authenticate

    echo -e "${BLUE}🗑️  Clearing all workflows...${NC}"

    WORKFLOWS=$(curl -s -b /tmp/n8n_session.txt "$BASE_URL/rest/workflows")    echo -e "${BLUE}🔑 Authenticating with n8n...${NC}"echo ""



    if echo "$WORKFLOWS" | grep -q "\"data\""; thenecho -e "${BLUE}📋 Current workflows:${NC}"

        echo "$WORKFLOWS" | jq -r '.data[] | "\(.id)|\(.name)"' | while IFS='|' read -r id name; do

            if [ -n "$id" ] && [ -n "$name" ]; then    RESPONSE=$(curl -s -c /tmp/n8n_session.txt -X POST "$BASE_URL/rest/login" \get_workflows

                delete_workflow "$id" "$name"

            fi        -H "Content-Type: application/json" \echo ""

        done

    else        -d "{\"emailOrLdapLoginId\":\"$N8N_EMAIL\",\"password\":\"$N8N_PASSWORD\"}")clear_all_workflows

        echo -e "${YELLOW}⚠️  No workflows found${NC}"

    fiecho ""

}

    if echo "$RESPONSE" | grep -q "\"id\""; thenecho -e "${GREEN}🎉 All workflows cleared!${NC}"

authenticate

echo ""        echo -e "${GREEN}✅ Authentication successful${NC}"

clear_all_workflows

echo ""        return 0# Cleanup

echo -e "${GREEN}🎉 Workflow cleanup completed!${NC}"

    elserm -f /tmp/n8n_session.txt

rm -f /tmp/n8n_session.txt        echo -e "${RED}❌ Authentication failed${NC}"
        echo "Response: $RESPONSE"
        exit 1
    fi
}

# Function to delete a workflow (simplified)
delete_workflow() {
    local workflow_id=$1
    local workflow_name=$2

    echo -e "${YELLOW}   Deleting: $workflow_name (ID: $workflow_id)${NC}"

    # Deactivate first
    curl -s -b /tmp/n8n_session.txt -X PATCH "$BASE_URL/rest/workflows/$workflow_id/activate" \
        -H "Content-Type: application/json" -d '{"active": false}' > /dev/null

    sleep 1

    # Then delete (skip manual archiving for now)
    RESPONSE=$(curl -s -b /tmp/n8n_session.txt -X DELETE "$BASE_URL/rest/workflows/$workflow_id")

    if echo "$RESPONSE" | grep -q "success" || [ -z "$RESPONSE" ]; then
        echo -e "${GREEN}     ✅ Successfully deleted${NC}"
    else
        echo -e "${YELLOW}     ⚠️  Deactivated (manual deletion may be needed)${NC}"
    fi
}

# Function to clear all workflows
clear_all_workflows() {
    echo -e "${BLUE}🗑️  Clearing all workflows...${NC}"

    WORKFLOWS=$(curl -s -b /tmp/n8n_session.txt "$BASE_URL/rest/workflows")

    if echo "$WORKFLOWS" | grep -q "\"data\""; then
        echo "$WORKFLOWS" | jq -r '.data[] | "\(.id)|\(.name)"' | while IFS='|' read -r id name; do
            if [ -n "$id" ] && [ -n "$name" ]; then
                delete_workflow "$id" "$name"
            fi
        done
    else
        echo -e "${YELLOW}⚠️  No workflows found${NC}"
    fi
}

# Main execution
authenticate
echo ""
clear_all_workflows
echo ""
echo -e "${GREEN}🎉 Workflow cleanup completed!${NC}"

# Cleanup
rm -f /tmp/n8n_session.txt