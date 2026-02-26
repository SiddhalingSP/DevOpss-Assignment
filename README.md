# DevOps Assignment

A multi-cloud deployment of a **FastAPI backend** and **Next.js frontend**, deployed on **AWS (ECS Fargate)** and **GCP (Cloud Run)** with full Infrastructure as Code, CI/CD, and environment separation.

## 📋 Quick Links

- [Architecture Document](docs/architecture.md) — Detailed design decisions, tradeoffs, and failure scenarios
- [AWS Terraform](terraform/aws/) — ECS Fargate infrastructure
- [GCP Terraform](terraform/gcp/) — Cloud Run infrastructure
- [CI/CD Pipelines](.github/workflows/) — Automated deployment workflows

## 🏗️ Architecture Overview

| | AWS | GCP |
|---|---|---|
| **Compute** | ECS Fargate (Managed Containers) | Cloud Run (Serverless Containers) |
| **Registry** | ECR | Artifact Registry |
| **Load Balancer** | ALB (path-based routing) | Cloud Run built-in |
| **Networking** | VPC + Private Subnets + NAT | VPC + Cloud NAT + Connector |
| **Secrets** | AWS Secrets Manager | GCP Secret Manager |
| **IaC State** | S3 (encrypted) + DynamoDB (locking) | GCS (versioned, built-in locking) |

## 📂 Project Structure

```
.
├── backend/                    # FastAPI backend application
│   ├── app/main.py            # 2 endpoints: /api/health, /api/message
│   └── requirements.txt       # Python dependencies
├── frontend/                   # Next.js frontend application
│   ├── pages/index.js         # Main page (calls backend)
│   └── package.json           # Node.js dependencies
├── docker/
│   ├── backend.Dockerfile     # Python 3.11-slim + health check
│   └── frontend.Dockerfile    # Multi-stage Node 18 build
├── terraform/
│   ├── aws/
│   │   ├── main.tf            # Root config (wires modules)
│   │   ├── state/             # S3 + DynamoDB state backend
│   │   ├── modules/
│   │   │   ├── networking/    # VPC, ALB, subnets, SGs
│   │   │   └── compute/       # ECS Fargate, ECR, IAM, auto-scaling
│   │   └── environments/
│   │       ├── dev/           # 1 instance, 256 CPU, no scaling
│   │       ├── staging/       # 2 instances, 512 CPU
│   │       └── prod/          # 2-10 instances, 1024 CPU, auto-scaling
│   └── gcp/
│       ├── main.tf            # Root config (wires modules)
│       ├── state/             # GCS state backend
│       ├── modules/
│       │   ├── networking/    # VPC, Cloud NAT, VPC Connector
│       │   └── compute/       # Cloud Run, Artifact Registry, SA
│       └── environments/
│           ├── dev/           # Scale to zero, max 1
│           ├── staging/       # Always on (1), max 3
│           └── prod/          # Always on (2), max 10
├── .github/workflows/
│   ├── deploy-aws.yml         # Build → Push → Terraform → Smoke test
│   └── deploy-gcp.yml         # Build → Push → Terraform → Smoke test
└── docs/
    └── architecture.md        # Full architecture decisions & tradeoffs
```

## 🚀 Deployment Guide

### Prerequisites
- [Terraform](https://terraform.io) >= 1.5.0
- [Docker](https://docker.com)
- [AWS CLI](https://aws.amazon.com/cli/) configured
- [gcloud CLI](https://cloud.google.com/sdk) configured

### Step 1: Set Up State Backends (One-Time)

**AWS:**
```bash
cd terraform/aws/state
terraform init
terraform apply
```

**GCP:**
```bash
cd terraform/gcp/state
terraform init
terraform apply -var="project_id=YOUR_GCP_PROJECT_ID"
```

### Step 2: Build Docker Images Locally (Optional)
```bash
# Backend
docker build -f docker/backend.Dockerfile -t devops-backend .

# Frontend
docker build -f docker/frontend.Dockerfile \
  --build-arg NEXT_PUBLIC_API_URL=http://localhost:8000 \
  -t devops-frontend .

# Test locally
docker run -p 8000:8000 devops-backend
docker run -p 3000:3000 devops-frontend
```

### Step 3: Deploy an Environment

**AWS (Dev):**
```bash
cd terraform/aws
terraform init -backend-config="key=aws/dev/terraform.tfstate"
terraform apply -var-file=environments/dev/dev.tfvars
```

**GCP (Dev):**
```bash
cd terraform/gcp
terraform init -backend-config="prefix=gcp/dev/terraform/state"
terraform apply -var-file=environments/dev/dev.tfvars -var="project_id=YOUR_PROJECT_ID"
```

### Step 4: CI/CD (Automatic)
Push to branches to trigger deployments:
- `develop` → **dev** environment
- `staging` → **staging** environment
- `main` → **prod** environment

## 🔒 Security

- **No secrets in code** — all secrets stored in AWS Secrets Manager / GCP Secret Manager
- **Least-privilege IAM** — separate execution and task roles
- **Network isolation** — backend in private subnets (AWS) / VPC-connected (GCP)
- **Encrypted state** — S3 AES-256 / GCS versioned

## 📊 Environment Comparison

| | Dev | Staging | Prod |
|---|---|---|---|
| **Purpose** | Developer testing | Pre-production QA | Live traffic |
| **AWS Instances** | 1 | 2 | 2-10 (auto-scaling) |
| **GCP Instances** | 0-1 (scale to zero) | 1-3 | 2-10 |
| **Auto-scaling** | ❌ | ❌ | ✅ (CPU > 70%) |
| **Circuit Breaker** | ✅ | ✅ | ✅ |

## 🔮 Future Scaling (10x)

1. Add CDN (CloudFront / Cloud CDN) in front of frontend
2. Multi-region deployment for HA
3. Database layer if app becomes stateful
4. API Gateway for rate limiting

## API Endpoints

- `GET /api/health` → `{"status": "healthy", "message": "Backend is running successfully"}`
- `GET /api/message` → `{"message": "You've successfully integrated the backend!"}`
