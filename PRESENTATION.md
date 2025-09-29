# ⚡ N8N Workflow - AI Based Code Review System

Minimal, visual, slide-ready overview.

---

## Introduction
- What: Local, automated first-pass code review using n8n + Ollama
- Why: Faster feedback, consistent standards, private by design
- How: Webhook → analyze PR diff or repo → LLM review → JSON + Excel

---

## Problem (Why)
- Slow, inconsistent, costly manual reviews
- Bottlenecks for senior devs; shallow feedback under deadlines

## Solution (What)
- AI first-pass review (local, secure, fast, consistent)
- PR diff or full repo analysis → JSON + Excel report

---

## Architecture (High-level)
```mermaid
graph LR
    U[User: PR/Repo URL] --> W[n8n Workflow]
    W -->|Prompt| O[Ollama LLM]
    O -->|Review Text| W
    W --> R[JSON + Excel Report]
```

## Workflow (Summary)
```mermaid
graph TD
    A[Webhook /review] --> B[Sanitize]
    B --> C{prUrl?}
    C -- yes --> D[Build .patch → GET]
    C -- no  --> E[Shallow git clone]
    D --> F[Assemble input]
    E --> F
    F --> G[Cap size → Build prompt]
    G --> H[Ollama]
    H --> I[Parse → Markdown + Score]
    I --> J[Excel]
    J --> K[Respond]
```

---

## Requirements (HW/SW)
- Software: Docker + docker compose
- Apple Silicon (M1–M4): 8 GB RAM+, 4+ cores (ARM64)
- Intel Mac (x86_64): 8 GB RAM+, 4+ cores (AMD64)
- Windows/Ubuntu (CPU): 8 GB RAM+, 4+ cores (AMD64)
- Windows/Ubuntu (NVIDIA GPU): 8 GB RAM+, NVIDIA GPU + Container Toolkit

---

## Stack (Used)
- n8n, Ollama (e.g., codellama:7b)
- PostgreSQL, Docker, Open WebUI, cAdvisor (opt.)

## Journey (Flow)
1) Start stack → 2) Import workflow → 3) POST /webhook/review → 4) Receive JSON + Excel

---

## Impact (Estimates)
- ⏱️ Review speed: up to +70%
- ✨ Quality uplift: +15–20%
- 🧠 Senior focus time: +40%

---

## Trust & Verification
- AI ≠ final authority; treat as first-pass filter
- Always do a brief human sanity check, esp. security/logic

## Extra Check (Recommendation)
- Run project tests/linters on PRs alongside AI review for corroboration

---

## Improvement Scope
- Fine-tune with team/org training data
- CI/CD integration (comments on PRs)
- Optional: integrate subscription AI reviewer (e.g., Devin) for faster/deeper audits

---

## Alternatives (Build vs Buy)
- Local LLM (this) → +Private, +Low cost, -Model limits
- Managed LLM APIs → +Quality/scale, -Data exposure, -Variable costs
- Static analyzers (ESLint/Semgrep/Sonar) → +Deterministic, -Low context
- PR assistants (Copilot/CodeClimate) → +Easy adoption, -Vendor lock-in
- Autonomous agents (e.g., Devin) → +Depth, -Subscription, -Governance controls

## Trade-offs
- Pros: Local-first privacy, reproducible, extensible, fast feedback
- Cons: Varying accuracy, prompt upkeep, compute limits on large repos

## Feasibility
- Tech: Docker+n8n+Ollama+Postgres → high feasibility, low integration risk
- Org: Works offline; aligns with strict security/compliance
- Scale: Cap bundle sizes; shard diffs; add GPU if needed

## Business & HR Impact
- Candidate CV/code tests: auto pre-screen, consistent rubric, 50–60% reviewer time saved
- Internal repos: faster PR cycles, fewer review iterations, standardized quality signal

## KPIs
- Lead time to review, PR cycle time, rework rate
- Defect density post-merge, standards adherence
- % PRs passing first-pass AI gate

## Risks & Mitigations
- Hallucinations → structured prompts, human sign-off
- Sensitive data → local models, secret redaction, scoped access
- Quality drift → periodic calibration and rubric tests

## Cost & ROI (Rough)
- Infra: local Docker (CPU), optional GPU
- Time saved: 30–60 min per PR first-pass → compounding team ROI
- Licenses: optional for premium agents only

## Roadmap
1) Pilot with 1–2 teams → calibrate rubric
2) CI/CD PR comments with KPIs
3) Fine-tune on org code for precision
4) Hybrid: local + managed LLM for edge cases

## Conclusion
- Faster feedback, consistent standards, local-first privacy
