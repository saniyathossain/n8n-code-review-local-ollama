# 🚀 AI Code Review System

A Docker-based n8n system for AI-powered code analysis of GitHub repositories and pull requests using local Ollama models.

## 📋 Table of Contents
- [Quick Start](#-quick-start)
- [API Usage](#-api-usage)
- [System Services](#-system-services)
- [Workflow Logic](#-workflow-logic)
- [Platform Notes](#-platform-notes)
- [Troubleshooting](#-troubleshooting)

---

## 🚀 Quick Start

**1. Configure Credentials**

Update `docker/.envs/n8n.env` with your desired n8n login details. **Do not use production credentials.**
```env
N8N_EMAIL=your-email@example.com
N8N_PASSWORD=your-password
```

**2. Start Services**

Navigate to the `docker` directory and use Docker Compose to build and run the services in the background.
```bash
cd docker
docker compose up -d --build
```

**3. Import and Activate Workflow Manually**

1.  **Open n8n**: Navigate to [http://localhost:5678](http://localhost:5678) and log in with the credentials you configured.
2.  **Import Workflow**: Click on the "Workflows" tab, then click the "Import from File" button.
3.  **Select File**: Choose the `codes/code-review-system/workflow.json` file from this project.
4.  **Activate**: After importing, you will be taken to the workflow canvas. Click the **"Active" toggle** at the top-right of the screen to enable the webhook.

**4. Verify Setup**

- **n8n UI**: The "Code Review System" workflow should be visible and the toggle should show as "Active".
- **Ollama**: Check that Ollama is running by visiting [http://localhost:11434](http://localhost:11434).

---

## 🕹️ API Usage

Send a `POST` request to the webhook endpoint: `http://localhost:5678/webhook/review`.

### Example 1: Analyze a Pull Request
```bash
curl -X POST http://localhost:5678/webhook/review \
  -H "Content-Type: application/json" \
  -d '{
    "prUrl": "https://github.com/expressjs/express/pull/5438",
    "question": "Does this change follow the project''s coding standards?"
  }'
```

### Example 2: Analyze a Full Repository
```bash
curl -X POST http://localhost:5678/webhook/review \
  -H "Content-Type: application/json" \
  -d '{
    "repoUrl": "https://github.com/timolins/react-hot-toast.git",
    "branch": "main",
    "criteria": "Evaluate the project based on code clarity, dependency management, and overall structure."
  }'
```

---

## 🏗️ System Services

The `docker-compose.yml` file orchestrates the following services:

| Service | Port(s) | Description |
|---|---|---|
| `postgres` | `5432` | PostgreSQL database used by n8n for data persistence. |
| `n8n` | `5678` | The core workflow automation engine. |
| `ollama` | `11434` | Serves the local LLM for AI analysis. |
| `ollama-webui` | `8092` | A web interface for interacting directly with the Ollama service. |
| `cadvisor` | `8091` | (Monitoring profile) For monitoring container performance. |

---

## Workflow Logic

The n8n workflow is designed to handle two main scenarios: analyzing a specific GitHub Pull Request or analyzing an entire GitHub repository.

```mermaid
graph TD
    A[Webhook: POST /review] --> B(Sanitize Inputs);
    B --> C{Has prUrl?};
    C -- Yes --> D[Build .patch URL];
    D --> E[HTTP GET PR Patch];
    E --> F[Wrap Patch in Bundle];
    C -- No --> G[Git Clone Repo & Bundle Files];
    G --> H[Use Git Bundle];
    F --> I(Assemble Review Input);
    H --> I;
    I --> J(Cap Bundle Size);
    J --> K(Build Prompt for LLM);
    K --> L[Ollama HTTP Request];
    L --> M(Parse LLM Response);
    M --> N(Build Markdown & Extract Score);
    N --> O(Prepare Report Data);
    O --> P[Generate Excel Report];
    P --> Q(Assemble Final Response);
    Q --> R[Respond to Webhook with Excel Download];
```

---

## 🖥️ Platform Notes

### Ollama Configuration

The `docker-compose.yml` is pre-configured for Apple Silicon (ARM64). Adjust as needed for your platform.

#### Apple Silicon (M1/M2/M3/M4)
No changes are needed. The default `platform: linux/arm64` is correct.

#### Intel-Based Macs or x86-64 Linux/Windows
Change the `platform` for the `ollama` service in `docker-compose.yml`:
```yaml
# In docker-compose.yml, under the ollama service:
    platform: linux/amd64 # Changed from linux/arm64
```

#### Linux/Windows with NVIDIA GPU
Ensure the [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html) is installed. Then, modify the `ollama` service in `docker-compose.yml`:
```yaml
# In docker-compose.yml, under the ollama service:
    platform: linux/amd64
    deploy:
      resources:
        reservations:
          devices:
            - driver: nvidia
              count: 1 # Or 'all'
              capabilities: [gpu]
```

---

## 🔧 Troubleshooting

#### Webhook Not Working
1.  **Check n8n Logs**: `docker compose logs n8n`
2.  **Verify Workflow is Active**: In the n8n UI, open the "Code Review System" workflow and ensure the "Active" toggle at the top-right is on.
3.  **Re-import Workflow**: If issues persist, delete the workflow from the UI and re-import the `workflow.json` file.

#### Resetting the Environment
To start completely fresh, bring down the services and remove the Docker volumes. **This is destructive and will delete all n8n workflows and data.**
```bash
cd docker
docker compose down -v
```
After resetting, you will need to re-import the workflow manually.
