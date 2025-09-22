#!/bin/bash

# n8n Docker Compose Management Script
# Adapted for new directory structure

set -e

# Get the script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE} n8n Docker Compose Manager${NC}"
    echo -e "${BLUE} Project: $(basename "$PROJECT_ROOT")${NC}"
    echo -e "${BLUE}========================================${NC}"
}

# Change to script directory for docker compose commands
cd "$SCRIPT_DIR"

# Check if environment files exist
check_env_files() {
    local missing_files=()

    if [ ! -f .env ]; then
        missing_files+=(".env")
    fi

    if [ ! -f .envs/postgres.env ]; then
        missing_files+=(".envs/postgres.env")
    fi

    if [ ! -f .envs/n8n.env ]; then
        missing_files+=(".envs/n8n.env")
    fi

    if [ ${#missing_files[@]} -gt 0 ]; then
        print_warning "Missing environment files: ${missing_files[*]}"

        # Create missing files from examples
        for file in "${missing_files[@]}"; do
            if [ -f "${file}.example" ]; then
                print_status "Creating $file from template..."
                cp "${file}.example" "$file"
            else
                print_error "Template file ${file}.example not found!"
                return 1
            fi
        done

        print_warning "Environment files created. Please edit them with your configuration."
        print_warning "Don't forget to change the default passwords!"
    fi
}

# Start services
start_services() {
    print_status "Starting n8n services..."
    docker compose up -d --build

    print_status "Waiting for services to be ready..."
    sleep 15

    # Check if services are healthy
    if docker compose ps | grep -q "Up (healthy)"; then
        print_status "Services started successfully!"

        # Read port from environment file
        local n8n_port
        if [ -f .envs/n8n.env ]; then
            n8n_port=$(grep "^N8N_PORT=" .envs/n8n.env | cut -d'=' -f2 | tr -d '"')
        fi
        n8n_port=${n8n_port:-5678}

        print_status "n8n is accessible at: http://localhost:${n8n_port}"

        # Read credentials from environment file
        local n8n_user n8n_pass
        if [ -f .envs/n8n.env ]; then
            n8n_user=$(grep "^N8N_BASIC_AUTH_USER=" .envs/n8n.env | cut -d'=' -f2 | tr -d '"')
            n8n_pass=$(grep "^N8N_BASIC_AUTH_PASSWORD=" .envs/n8n.env | cut -d'=' -f2 | tr -d '"')
        fi
        print_status "Default credentials: ${n8n_user:-admin}/${n8n_pass:-admin} (change these!)"
    else
        print_error "Some services failed to start properly. Check logs with: $0 logs"
    fi
}

# Stop services
stop_services() {
    print_status "Stopping n8n services..."
    docker compose down
    print_status "Services stopped successfully!"
}

# Show logs
show_logs() {
    if [ -z "$1" ]; then
        docker compose logs -f
    else
        docker compose logs -f "$1"
    fi
}

# Show status
show_status() {
    print_status "Service status:"
    docker compose ps
}

# Update services
update_services() {
    print_status "Updating Docker images..."
    docker compose pull
    print_status "Restarting services..."
    docker compose up -d
    print_status "Update completed!"
}

# Backup data
backup_data() {
    local backup_dir="$PROJECT_ROOT/backups/$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$backup_dir"

    print_status "Creating backup in $backup_dir..."

    # Backup PostgreSQL
    if docker compose ps postgres | grep -q "Up"; then
        docker compose exec -T postgres pg_dump -U "${POSTGRES_NON_ROOT_USER:-n8n}" "${POSTGRES_DB:-n8n}" > "$backup_dir/database.sql"
        print_status "Database backup created"
    else
        print_warning "PostgreSQL service not running, skipping database backup"
    fi

    # Backup n8n data
    if docker compose ps n8n | grep -q "Up"; then
        docker compose exec -T n8n tar czf - /home/node/.n8n > "$backup_dir/n8n_data.tar.gz"
        print_status "n8n data backup created"
    else
        print_warning "n8n service not running, skipping data backup"
    fi

    # Backup codes directory if it exists
    if [ -d "$PROJECT_ROOT/codes" ] && [ "$(ls -A "$PROJECT_ROOT/codes")" ]; then
        tar czf "$backup_dir/codes.tar.gz" -C "$PROJECT_ROOT" codes/
        print_status "Codes directory backup created"
    fi

    print_status "Backup completed: $backup_dir"
}

# Development mode
dev_mode() {
    print_status "Switching to development mode..."

    # Update .env file to set development mode
    if [ -f .env ]; then
        sed -i.bak 's/DOCKER_BUILD_MODE=.*/DOCKER_BUILD_MODE=dev/' .env
        print_status "Build mode set to development"
    fi

    # Restart services
    docker compose down
    docker compose up -d --build

    print_status "Development mode activated"
}

# Production mode
prod_mode() {
    print_status "Switching to production mode..."

    # Update .env file to set production mode
    if [ -f .env ]; then
        sed -i.bak 's/DOCKER_BUILD_MODE=.*/DOCKER_BUILD_MODE=prod/' .env
        print_status "Build mode set to production"
    fi

    # Restart services
    docker compose down
    docker compose up -d --build

    print_status "Production mode activated"
}

# Clean up
cleanup() {
    print_status "Cleaning up Docker resources..."

    # Stop and remove containers
    docker compose down -v --remove-orphans

    # Remove unused Docker resources
    docker system prune -f

    print_status "Cleanup completed"
}

# Ollama management functions
setup_ollama() {
    print_status "Setting up Ollama with code review models..."

    # Check if Ollama is running
    if ! docker compose ps ollama | grep -q "Up"; then
        print_error "Ollama service is not running. Start services first with: $0 start"
        return 1
    fi

    # Get model from environment file
    local model="codellama:7b"
    if [ -f .envs/ollama.env ]; then
        model=$(grep "^OLLAMA_CODE_REVIEW_MODEL=" .envs/ollama.env | cut -d'=' -f2 | tr -d '"')
    fi

    print_status "Downloading model: $model (this may take several minutes...)"
    docker compose exec ollama ollama pull "$model"

    print_status "Model $model is ready for code review tasks!"
    print_status "You can now use Ollama in your n8n workflows at: http://ollama:11434"
}

list_ollama_models() {
    print_status "Available Ollama models:"
    if docker compose ps ollama | grep -q "Up"; then
        docker compose exec ollama ollama list
    else
        print_error "Ollama service is not running. Start services first with: $0 start"
    fi
}

ollama_shell() {
    print_status "Opening Ollama interactive shell..."
    if docker compose ps ollama | grep -q "Up"; then
        local model="codellama:7b"
        if [ -f .envs/ollama.env ]; then
            model=$(grep "^OLLAMA_CODE_REVIEW_MODEL=" .envs/ollama.env | cut -d'=' -f2 | tr -d '"')
        fi
        docker compose exec ollama ollama run "$model"
    else
        print_error "Ollama service is not running. Start services first with: $0 start"
    fi
}

# Main script
print_header

case "$1" in
    start)
        check_env_files
        start_services
        ;;
    stop)
        stop_services
        ;;
    restart)
        stop_services
        sleep 2
        start_services
        ;;
    logs)
        show_logs "$2"
        ;;
    status)
        show_status
        ;;
    update)
        update_services
        ;;
    backup)
        backup_data
        ;;
    dev)
        dev_mode
        ;;
    prod)
        prod_mode
        ;;
    cleanup)
        cleanup
        ;;
    setup-ollama)
        setup_ollama
        ;;
    ollama-models)
        list_ollama_models
        ;;
    ollama-shell)
        ollama_shell
        ;;
    *)
        echo "Usage: $0 {start|stop|restart|logs|status|update|backup|dev|prod|cleanup|setup-ollama|ollama-models|ollama-shell}"
        echo ""
        echo "Commands:"
        echo "  start        - Start all services"
        echo "  stop         - Stop all services"
        echo "  restart      - Restart all services"
        echo "  logs         - Show logs (optional: specify service name)"
        echo "  status       - Show service status"
        echo "  update       - Update Docker images and restart"
        echo "  backup       - Create backup of database and n8n data"
        echo "  dev          - Switch to development mode"
        echo "  prod         - Switch to production mode"
        echo "  cleanup      - Clean up Docker resources"
        echo "  setup-ollama - Download and setup Ollama models for code review"
        echo "  ollama-models - List available Ollama models"
        echo "  ollama-shell - Open interactive Ollama shell"
        echo ""
        echo "Examples:"
        echo "  $0 start"
        echo "  $0 logs n8n"
        echo "  $0 setup-ollama"
        echo "  $0 ollama-shell"
        echo ""
        echo "Working directory: $SCRIPT_DIR"
        echo "Project root: $PROJECT_ROOT"
        exit 1
        ;;
esac