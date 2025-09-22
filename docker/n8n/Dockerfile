# Multi-stage Dockerfile for n8n
# Base stage with common dependencies
FROM docker.n8n.io/n8nio/n8n:latest as base

# Build arguments
ARG N8N_PLUGINS=all

USER root

# Install additional system dependencies if needed
RUN apk add --no-cache \
    curl \
    jq \
    bash \
    git \
    openssh-client \
    python3 \
    py3-pip \
    && rm -rf /var/cache/apk/*

# Create codes directory for custom workflows/scripts
RUN mkdir -p /home/node/codes && chown -R node:node /home/node/codes

USER node

# Install n8n plugins based on selection
RUN if [ "$N8N_PLUGINS" = "all" ]; then \
        echo "Installing all n8n community nodes..." && \
        npm install -g \
            n8n-nodes-aws \
            n8n-nodes-google \
            n8n-nodes-slack \
            n8n-nodes-github \
            n8n-nodes-microsoft \
            n8n-nodes-salesforce \
            n8n-nodes-shopify \
            n8n-nodes-telegram \
            n8n-nodes-discord \
            n8n-nodes-wordpress \
            n8n-nodes-mysql \
            n8n-nodes-mongodb \
            n8n-nodes-redis \
            n8n-nodes-elasticsearch \
            n8n-nodes-docker \
            n8n-nodes-kubernetes \
            n8n-nodes-jenkins \
            n8n-nodes-jira \
            n8n-nodes-confluence \
            n8n-nodes-trello \
            n8n-nodes-asana \
            n8n-nodes-notion \
            n8n-nodes-airtable \
            n8n-nodes-supabase \
            n8n-nodes-firebase \
            n8n-nodes-sendgrid \
            n8n-nodes-mailchimp \
            n8n-nodes-stripe \
            n8n-nodes-paypal \
            n8n-nodes-twilio \
            n8n-nodes-openai \
            n8n-nodes-anthropic \
            n8n-nodes-replicate \
            n8n-nodes-huggingface \
            n8n-nodes-pinecone \
            n8n-nodes-chromadb \
            n8n-nodes-pdf \
            n8n-nodes-xml \
            n8n-nodes-csv \
            n8n-nodes-rss \
            n8n-nodes-crypto \
            n8n-nodes-qr \
            n8n-nodes-barcode \
            n8n-nodes-ftp \
            n8n-nodes-ssh \
            n8n-nodes-mqtt \
            n8n-nodes-kafka; \
    elif [ "$N8N_PLUGINS" = "minimal" ]; then \
        echo "Using minimal n8n installation (core only)"; \
    else \
        echo "Installing custom n8n plugins: $N8N_PLUGINS" && \
        if [ -n "$N8N_PLUGINS" ]; then \
            echo "$N8N_PLUGINS" | tr ',' '\n' | while read plugin; do \
                if [ -n "$plugin" ]; then \
                    npm install -g "$plugin" || echo "Warning: Failed to install $plugin"; \
                fi; \
            done; \
        fi; \
    fi

# Development stage
FROM base as dev

# Install development tools and packages
USER root
RUN apk add --no-cache \
    vim \
    nano \
    htop \
    && rm -rf /var/cache/apk/*

USER node

# Set development environment variables
ENV NODE_ENV=development
ENV N8N_LOG_LEVEL=debug

# Expose additional port for debugging if needed
EXPOSE 9229

# Production stage
FROM base as prod

# Set production environment variables
ENV NODE_ENV=production
ENV N8N_LOG_LEVEL=info

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:5678/healthz || exit 1

# Default stage (fallback to production)
FROM prod as default