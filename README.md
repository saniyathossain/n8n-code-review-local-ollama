# 🚀 AI-Powered GitHub Code Review System

> **Complete Docker-based n8n automation system for analyzing GitHub repositories with AI**

## 📋 Table of Contents
- [Quick Start](#-quick-start)
- [System Architecture](#-system-architecture)
- [API Usage](#-api-usage)
- [Sample Data Examples](#-sample-data-examples)
- [Troubleshooting](#-troubleshooting)

---

## 🚀 Quick Start

### 1. Start Services
```bash
cd docker
docker-compose up -d
```

### 2. Import Workflow
```bash
cd codes/code-review-system
./import-workflow.sh
```

### 3. Activate Webhook
1. Open http://localhost:5678
2. Login: `user@mail.com` / `secret`
3. Find "Smart Code Review System" workflow
4. **Click toggle to activate**

### 4. Test System
```bash
curl -X POST http://localhost:5678/webhook/code-review \
  -H "Content-Type: application/json" \
  -d '{"mode": "simple", "github_url": "https://github.com/facebook/react", "focus": "React patterns"}'
```

---

## 🏗️ System Architecture

```
┌─────────────────┐    ┌──────────────┐    ┌─────────────────┐
│   GitHub URL    │───▶│   n8n API    │───▶│  AI Analysis    │
│   Repository    │    │   Webhook     │    │  (Ollama)       │
└─────────────────┘    └──────────────┘    └─────────────────┘
                                │
                                ▼
┌─────────────────┐    ┌──────────────┐    ┌─────────────────┐
│   JSON Report   │◀───│  PostgreSQL  │───▶│  Excel Export   │
│   Response      │    │   Database    │    │  (Optional)     │
└─────────────────┘    └──────────────┘    └─────────────────┘
```

### Components
- **n8n**: Workflow automation (Port: 5678)
- **PostgreSQL**: Data storage (Port: 5432)
- **Ollama**: AI model for code analysis (Port: 11434)
- **Docker**: Container orchestration

### Memory Allocation (M4 MacBook Optimized)
- n8n: 3GB
- PostgreSQL: 1GB
- Ollama: 4GB
- **Total**: 8GB

---

## 📡 API Usage

### Simple Mode (Quick Analysis)
```bash
POST /webhook/code-review
{
  "mode": "simple",
  "github_url": "https://github.com/facebook/react",
  "focus": "React patterns and performance"
}
```

### Advanced Mode (Detailed Analysis)
```bash
POST /webhook/code-review
{
  "mode": "advanced",
  "github_url": "https://github.com/microsoft/vscode",
  "excel_export": true,
  "train_model": true,
  "questions": [
    {"id": "q1", "text": "TypeScript quality?", "weight": 40, "mandatory": true},
    {"id": "q2", "text": "Architecture scalability?", "weight": 35, "mandatory": true}
  ],
  "criteria": [
    {"name": "TypeScript Quality", "weight": 50, "max_score": 10},
    {"name": "Architecture", "weight": 50, "max_score": 10}
  ],
  "training_data": {
    "repositories": [
      {"url": "https://github.com/facebook/react", "score": 9.2},
      {"url": "https://github.com/angular/angular", "score": 8.8}
    ],
    "accuracy_target": 90
  }
}
```

---

## 📊 Sample Data Examples

### Simple Mode Response
```json
{
  "mode": "simple",
  "repository": "facebook/react",
  "url": "https://github.com/facebook/react",
  "focus_area": "React patterns and performance",
  "overall_score": 8.7,
  "quick_scores": {
    "code_quality": 8.9,
    "maintainability": 8.5,
    "documentation": 7.8,
    "performance": 9.2
  },
  "ai_feedback": "Quick analysis of react: Code shows good performance patterns with professional implementation approach. Focus area: React patterns and performance",
  "recommendations": [
    "Consider adding more comprehensive unit tests",
    "Enhance inline code documentation",
    "Implement automated code quality checks"
  ],
  "analysis_type": "Quick Review",
  "timestamp": "2025-09-20T08:30:00.000Z"
}
```

### Advanced Mode Response
```json
{
  "mode": "advanced",
  "repository": "microsoft/vscode",
  "url": "https://github.com/microsoft/vscode",
  "overall_score": 8.9,
  "question_scores": {
    "q1": {
      "question": "TypeScript quality?",
      "score": 9.1,
      "weight": 40,
      "mandatory": true,
      "feedback": "Code follows industry standards excellently"
    },
    "q2": {
      "question": "Architecture scalability?",
      "score": 8.7,
      "weight": 35,
      "mandatory": true,
      "feedback": "Code follows industry standards excellently"
    }
  },
  "criteria_scores": {
    "typescript_quality": {
      "name": "TypeScript Quality",
      "score": 9.1,
      "max_score": 10,
      "weight": 50,
      "percentage": 91
    },
    "architecture": {
      "name": "Architecture",
      "score": 8.7,
      "max_score": 10,
      "weight": 50,
      "percentage": 87
    }
  },
  "excel_export_requested": true,
  "model_training": {
    "status": "training_initiated",
    "model_type": "custom_code_review",
    "training_repos": 2,
    "estimated_time": "15-30 minutes",
    "model_id": "custom_model_1726825800000",
    "accuracy_target": 90
  },
  "analysis_type": "Detailed Review",
  "timestamp": "2025-09-20T08:30:00.000Z"
}
```

### Scoring Metrics Table

| Metric | Range | Description |
|--------|-------|-------------|
| Overall Score | 0-10 | Weighted average of all criteria |
| Code Quality | 0-10 | Best practices, patterns, maintainability |
| Documentation | 0-10 | Inline comments, README, API docs |
| Testing | 0-10 | Unit tests, integration tests, coverage |
| Performance | 0-10 | Optimization, memory usage, speed |
| Security | 0-10 | Vulnerabilities, secure coding practices |

---

## 🔧 Troubleshooting

### Common Issues

#### 1. Webhook Not Working
```bash
# Check if workflow is active
curl -s http://localhost:5678/healthz

# Manual activation required in UI
# Go to http://localhost:5678 and toggle workflow
```

#### 2. Service Health Check
```bash
# n8n
curl http://localhost:5678/healthz

# PostgreSQL
docker exec -it n8n_postgres psql -U n8n -c "SELECT 1;"

# Ollama
curl http://localhost:11434/api/tags
```

#### 3. Re-import Workflow
```bash
cd codes/code-review-system
./clear-workflows.sh  # Clear all workflows
./import-workflow.sh  # Re-import latest
```

#### 4. Reset Database
```bash
cd docker
docker-compose down -v  # Remove volumes
docker-compose up -d    # Restart fresh
```

### File Structure
```
n8n-v1/
├── README.md                           # This file
├── docker/
│   ├── .envs/
│   │   ├── n8n.env                    # N8N_EMAIL, N8N_PASSWORD
│   │   ├── postgres.env               # Database config
│   │   └── ollama.env                 # AI model config
│   ├── docker-compose.yml             # Production setup
│   └── docker-compose.overide.yml     # Development setup
└── codes/code-review-system/
    ├── workflow.json                   # Working workflow
    ├── import-workflow.sh              # Import script
    ├── clear-workflows.sh              # Cleanup script
    └── database/                       # Database files
        ├── init-data.sql
        └── schema.sql
```

### Environment Configuration
```env
# docker/.envs/n8n.env
N8N_EMAIL=user@mail.com
N8N_PASSWORD=secret
N8N_HOST=localhost
N8N_PORT=5678
```

---

## 🎯 Use Cases

- **Code Quality Assessment**: Automated repository analysis
- **Team Standards Enforcement**: Consistent review criteria
- **Due Diligence**: Technical evaluation for acquisitions
- **Learning & Mentoring**: Educational code feedback
- **CI/CD Integration**: Automated quality gates

---

**Ready to analyze repositories with AI! 🚀**