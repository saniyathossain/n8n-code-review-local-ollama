# 🚀 AI Code Review System

A Docker-based n8n system for AI-powered code analysis of GitHub repositories and pull requests using local Ollama models.

## 📋 Table of Contents
- [Quick Start](#-quick-start)
- [API Usage](#-api-usage)
- [System Services](#-system-services)
- [Platform Notes](#-platform-notes)
- [Management Scripts](#-management-scripts)
- [Troubleshooting](#-troubleshooting)

---

## 🚀 Quick Start

**1. Configure Credentials**

Update `docker/.envs/n8n.env` with your desired n8n login.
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

**3. Import and Activate Workflow**

Navigate to the `codes/code-review-system` directory and run the import script.
```bash
cd ../codes/code-review-system
./import-workflow.sh
```
This script authenticates with n8n, removes any old version of the workflow, and activates the new one.

**4. Verify Setup**

- **n8n UI**: Open [http://localhost:5678](http://localhost:5678) and log in. The "Code Review System" workflow should be visible and active.
- **Ollama**: Check that Ollama is running by visiting [http://localhost:11434](http://localhost:11434).

---

## 🕹️ API Usage

Send a `POST` request to the webhook endpoint: `http://localhost:5678/webhook/review`.

### Example 1: Analyze a Pull Request
This example analyzes a pull request from the Express.js repository.
```bash
curl -X POST http://localhost:5678/webhook/review \
  -H "Content-Type: application/json" \
  -d '{
    "prUrl": "https://github.com/expressjs/express/pull/5438",
    "question": "Does this change follow the project''s coding standards?"
  }'
```

### Example 2: Analyze a Full Repository
This example clones the `main` branch of the `react-hot-toast` repository and scores it.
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
| `n8n` | `5678` | The core workflow automation engine that runs the code review logic. |
| `ollama` | `11434` | Serves the local LLM for AI analysis. Configured for ARM64 (Apple Silicon) by default. |
| `ollama-webui` | `8092` | A web interface for interacting directly with the Ollama service. |
| `cadvisor` | `8091` | (Monitoring profile) Google's cAdvisor, for monitoring container performance. |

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

### Process Flow
1.  **Webhook**: The workflow starts when it receives a `POST` request with parameters like `prUrl` or `repoUrl`.
2.  **Sanitize Inputs**: It cleans and validates the incoming data.
3.  **Conditional Branch (Has prUrl?)**:
    - If a `prUrl` is provided, the workflow fetches the `.patch` file for the PR, which contains the code differences.
    - If no `prUrl` is given, it falls back to cloning the specified `repoUrl` and `branch`, bundling the source files it finds.
4.  **Assemble Input**: The collected code (either from the patch or the repo clone) is assembled into a single "code bundle".
5.  **Build Prompt**: A detailed prompt is constructed for the AI, including the code bundle, any user-provided `question` or `criteria`, and formatting instructions.
6.  **Ollama Request**: The prompt is sent to the local Ollama model for analysis.
7.  **Parse & Format**: The AI's response is parsed, formatted into clean markdown, and a score is extracted if applicable.
8.  **Generate Report**: The final review, metadata, and score are used to generate an `.xlsx` Excel file.
9.  **Respond**: The workflow sends a final JSON response back to the user and triggers a browser download for the generated Excel report.

## 🖥️ Platform Notes

### Ollama Configuration

The `docker-compose.yml` file is pre-configured for Apple Silicon (ARM64) but can be easily adjusted for other platforms.

#### Apple Silicon (M1/M2/M3/M4)
No changes are needed. The default `platform: linux/arm64` is correct.

#### Intel-Based Macs or x86-64 Linux/Windows
If you are on an Intel Mac or a standard x86-64 machine, change the `platform` for the `ollama` service in `docker-compose.yml`:
```yaml
# In docker-compose.yml, under the ollama service:
    platform: linux/amd64 # Changed from linux/arm64
```

#### Linux/Windows with NVIDIA GPU
To enable **NVIDIA GPU acceleration**, you must have the [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html) installed. Then, modify the `ollama` service in `docker-compose.yml`:

1.  Set the platform to `linux/amd64` (if not already).
2.  Uncomment the `deploy` section.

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

## 🛠️ Management Scripts

Located in `codes/code-review-system/`:

-   `import-workflow.sh`: Idempotent script that imports and activates the workflow. It safely deletes any old version first.
-   `clear-workflows.sh`: A utility to delete *all* workflows from your n8n instance. Use with caution.

---

## 🔧 Troubleshooting

#### Webhook Not Working
1.  **Check n8n Logs**: `docker compose logs n8n`
2.  **Verify Workflow is Active**: Check the n8n UI at [http://localhost:5678](http://localhost:5678).
3.  **Rerun Import Script**: This can resolve registration issues.

#### Resetting the Environment
To start fresh, bring down the services and remove the Docker volumes. **This is destructive and will delete all n8n workflows and data.**
```bash
cd docker
docker compose down -v
```
Then, run `docker compose up -d` and the `import-workflow.sh` script again.
