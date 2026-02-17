# FinPilot

Real‑Time Fraud Detection Platform built on top of **EventFlow**, demonstrating end‑to‑end deployment of a Machine Learning anomaly detection system using Kafka, FastAPI, AWS SageMaker, and Next.js.

FinPilot is a **production‑style architecture** that shows how real companies deploy ML models safely into existing systems.

---

#Why FinPilot Exists

Most ML models never leave Jupyter notebooks.

Because companies are afraid to touch production systems:

• Payments must not break
• Core flows must not slow down
• Business continuity is sacred

FinPilot demonstrates how to deploy an AI fraud detection pipeline.

---

# Architecture Overview

External systems send transaction events.

These events are ingested safely, streamed through Kafka, scored by an ML model trained on AWS SageMaker, and visualized in real‑time dashboards.

### FinPilot System Design (target architecture)

```mermaid
flowchart LR

External["External System"]
Webhook["Webhook Ingestion<br/>(FastAPI Producer)"]

Raw["Topic<br/>transactions.raw"]
Validated["Topic<br/>transactions.validated"]
Scored["Topic<br/>transactions.scored"]
Anomalies["Topic<br/>transactions.anomalies"]
DLQ["Topic<br/>transactions.dlq"]
ModelUpdates["Topic<br/>model.updates"]

Validator["Validation Service"]
Scoring["ML Scoring Service<br/>(Inference)"]
Analytics["Analytics Service"]
Storage["Storage Service"]
Trainer["Model Training Pipeline<br/>(AWS SageMaker)"]

External -->|signed webhook| Webhook
Webhook -->|produce| Raw

Raw -->|consume| Validator
Validator -->|pass| Validated
Validator -->|fail| DLQ

Validated -->|consume| Scoring
Validated -->|consume| Analytics
Validated -->|consume| Storage

Scoring -->|produce| Scored
Scoring -->|high-risk route| Anomalies
Scoring -->|fail| DLQ

Trainer -->|publish model version| ModelUpdates
ModelUpdates -. reload model .-> Scoring
```

### EventFlow Reference Implementation (current backbone)

```mermaid
flowchart LR

Client["Client / External System"]
Provider["External Payment Simulator"]
API["API Producer<br/>(FastAPI)"]

Raw["Topic<br/>transactions.raw"]
Validated["Topic<br/>transactions.validated"]
DLQ["Topic<br/>transactions.dlq"]
Scored["Topic<br/>transactions.scored (Planned)"]

Validator["Validator Consumer<br/>(Business rules)"]
Analytics["Analytics Consumer<br/>(Metrics fan-out)"]
Persistence["Persistence Consumer<br/>(PostgreSQL writer)"]
AI["Inference Consumer<br/>(Planned)"]

Client -->|POST /authorize| Provider
Provider -->|signed webhook| API
API -->|produce raw event| Raw

Raw -->|consume| Validator
Validator -->|produce| Validated
Validator -->|fail| DLQ

Validated -->|consume| Analytics
Validated -->|consume| Persistence
Validated -. planned scoring .-> AI
AI -. produce .-> Scored
AI -. fail .-> DLQ
Persistence -->|fail| DLQ
```

---

# Repository Structure

```
FinPilot/
│
├── EventFlow/              # Reusable event‑driven backbone
│
├── ml-pipeline/            # Training + experiments
│   ├── data/
│   ├── training/
│   ├── evaluation/
│   └── sagemaker/
│
├── inference-service/      # FastAPI ML consumer
├── synthetic-generator/    # Real‑time event simulator
├── dashboard/              # Next.js monitoring UI
└── infra/                  # Terraform + Docker
```

Each component is independent and replaceable.

---

# Kafka Topics

FinPilot uses domain‑based event topics:

```
transactions.raw
transactions.validated
transactions.scored
transactions.anomalies
transactions.dlq
model.updates
```

These topics allow replay, monitoring, safe integration, and scalable AI deployment.

---

# 🤖 Machine Learning Pipeline

## Dataset

Models are trained on the well‑known **ULB Credit Card Fraud Dataset**, widely used for benchmarking fraud detection algorithms.

Because the dataset is highly imbalanced (0.17% fraud), evaluation focuses on:

• Precision‑Recall AUC
• Recall at fixed precision
• ROC‑AUC

Synthetic generators simulate real‑time fraud patterns for streaming evaluation.

---

## Training Workflow

1. Raw events stored in S3
2. AWS SageMaker training job runs
3. Model stored in Model Registry
4. `model.updates` event published
5. Inference service reloads model

This demonstrates real ML lifecycle management.

---

# ⚡ Inference Service

FastAPI consumer that:

• Consumes validated transactions
• Loads latest model from S3
• Scores anomalies in real time
• Publishes results to Kafka

The service is stateless and horizontally scalable.

---

# 📊 Real‑Time Monitoring

Prometheus + Grafana dashboards track:

• anomaly rate
• event throughput
• model latency
• score distribution

This helps detect drift and production issues early.

---

# 🧪 Synthetic Event Generator

A configurable generator simulates real‑time fraud patterns:

Examples:

• sudden amount spikes
• impossible location jumps
• new device anomalies
• burst traffic attacks

This allows stress‑testing without real financial data.

---

# 🔐 API Gateway

Separates authentication and rate limiting from ML services.

Possible implementations:

• FastAPI Gateway
• Kong
• Nginx

---

# Tech Stack

• Apache Kafka
• FastAPI
• Next.js
• AWS SageMaker
• Prometheus + Grafana
• Docker + Terraform

Inspired by real production architectures from PayTech systems and EU research projects.

---

# 🎯 What FinPilot Demonstrates

✔ Event‑driven system design
✔ Production ML deployment
✔ Real‑time anomaly detection
✔ AWS training lifecycle
✔ Scalable backend architecture
✔ Monitoring and observability

This project shows how AI systems are deployed safely in real companies.

---

# Running Locally

```
docker compose up
```

Then:

• Send webhook events
• Watch anomalies in Grafana
• View dashboard in Next.js

---

# Related Projects

FinPilot builds on:

• EventFlow – event‑driven integration backbone
• Cloud‑Doc‑Intel – AWS deployment patterns
• Real‑Time‑Fraud‑Detection‑System – early ML prototype

Together they show the evolution from prototype to production.

---

# Future Work

• Online learning models
• Concept drift detection
• Case‑management dashboard
• Multi‑tenant fraud scoring
• Integration with real PSP APIs

---

# 🤝 Contributions

PRs and ideas are welcome. This project is meant as an educational reference for engineers building real AI systems.

---

# 📄 License

MIT License

---

**FinPilot** – From EventFlow to Production ML 🚀
