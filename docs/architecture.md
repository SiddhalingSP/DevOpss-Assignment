# Architecture Document — DevOps Assignment

## Overview
This document explains the architecture, design decisions, tradeoffs, and failure scenarios for deploying a **FastAPI backend + Next.js frontend** on **AWS (ECS Fargate)** and **GCP (Cloud Run)**.

---

## 1. Cloud Platform Choices

| | AWS | GCP |
|---|---|---|
| **Compute** | ECS Fargate | Cloud Run |
| **Container Registry** | ECR | Artifact Registry |
| **Load Balancer** | ALB (Layer 7) | Cloud Run built-in |
| **Secrets** | AWS Secrets Manager | GCP Secret Manager |
| **Networking** | VPC + Private Subnets + NAT | VPC + Cloud NAT + Connector |
| **State Storage** | S3 + DynamoDB | GCS (built-in locking) |

### Why Two Different Approaches?
- **AWS ECS Fargate**: Provides fine-grained control over networking (VPC, security groups, ALB routing). Represents a "managed containers" approach.
- **GCP Cloud Run**: Fully serverless — no VPC required for basic use, auto-TLS, scale-to-zero. Represents a "serverless containers" approach.

This diversity satisfies the assignment requirement to show different infrastructure choices per cloud.

---

## 2. Architecture Diagrams

### AWS Architecture
```
Internet → ALB (Public Subnet) → [ Frontend Container | Backend Container ] (Private Subnets)
                                            ↓
                                    AWS Secrets Manager
```
- **ALB** routes `/api/*` to backend (port 8000), everything else to frontend (port 3000)
- **Containers** run in private subnets — not directly accessible from internet
- **NAT Gateway** allows containers to pull images and access external APIs

### GCP Architecture
```
Internet → Cloud Run (Frontend) → Cloud Run (Backend) → GCP Secret Manager
                    ↑
            Automatic HTTPS
```
- **Cloud Run** provides automatic TLS, load balancing, and scaling
- **VPC Connector** links Cloud Run to the private VPC network
- No manual load balancer configuration needed

---

## 3. Environment Differences

| | Dev | Staging | Prod |
|---|---|---|---|
| **AWS CPU** | 256 (0.25 vCPU) | 512 (0.5 vCPU) | 1024 (1 vCPU) |
| **AWS Memory** | 512 MB | 1024 MB | 2048 MB |
| **AWS Instances** | 1 | 2 | 2 (auto-scale to 10) |
| **GCP Min** | 0 (scale to zero) | 1 (always on) | 2 (always on) |
| **GCP Max** | 1 | 3 | 10 |
| **Auto-scaling** | ❌ | ❌ | ✅ (CPU > 70%) |
| **Container Insights** | ❌ | ❌ | ✅ |

---

## 4. Networking & Security

### Network Isolation
- **AWS**: Backend runs in **private subnets**. Only the ALB is in the public subnet.
- **GCP**: Cloud Run services use **VPC Connector** with `PRIVATE_RANGES_ONLY` egress.

### Secrets Management
- Secrets are stored in **AWS Secrets Manager** / **GCP Secret Manager**
- Never committed to Git, never baked into Docker images
- ECS task roles and GCP service accounts use **least-privilege** access

### IAM & Least Privilege
- **AWS**: Separate `Task Execution Role` (pulls images, writes logs) and `Task Role` (app-level, secrets only)
- **GCP**: Dedicated service account per environment with only `secretmanager.secretAccessor` role

---

## 5. IaC State Management

| Item | AWS | GCP |
|---|---|---|
| **Storage** | S3 bucket (versioned, AES-256 encrypted) | GCS bucket (versioned) |
| **Locking** | DynamoDB table | GCS built-in locking |
| **Isolation** | Separate state key per environment | Separate prefix per environment |
| **Public Access** | Blocked (all 4 S3 public access blocks) | Uniform bucket-level access |

Each environment gets its own state file — `dev`, `staging`, and `prod` are completely isolated.

---

## 6. Failure Scenarios

| Scenario | What Happens | Recovery |
|---|---|---|
| Container crash | ECS/Cloud Run restarts automatically | Auto (health checks) |
| CPU spike | Auto-scaling adds instances (prod) | Auto (target tracking) |
| Bad deployment | Health checks fail → circuit breaker rolls back (AWS) | Auto |
| AZ failure (AWS) | ALB routes to healthy AZ | Auto (multi-AZ) |
| Region failure | Complete outage for that cloud | Manual: DNS switch to other cloud |
| Secret rotation | New task picks up new secret | Semi-auto (redeploy) |

### Deployment Safety
- **AWS**: `deployment_circuit_breaker` with `rollback = true` — automatically reverts failed deploys
- **GCP**: Cloud Run traffic splitting — can set `latest` to 0% during testing

---

## 7. What We Did NOT Do (And Why)

| Omission | Reason |
|---|---|
| **Kubernetes** | 2-endpoint app doesn't justify K8s operational overhead. ECS/Cloud Run provide the same HA with lower complexity. |
| **Database** | App is stateless — no data persistence needed. |
| **Multi-region** | Cost and complexity. Single region per cloud is sufficient for this scope. |
| **Custom domain + TLS** | Would require Route53/Cloud DNS setup. ALB/Cloud Run provide working endpoints. |
| **Service mesh** | No inter-service communication patterns that justify it. |
| **Helm charts** | Not using Kubernetes, not applicable. |

---

## 8. Scaling to 10x

If traffic increased 10x:

1. **Immediate** (handled automatically):
   - AWS auto-scaling expands from 2 → 10 instances
   - GCP Cloud Run scales to 10 instances

2. **Near-term changes needed**:
   - Add CloudFront/Cloud CDN in front of the frontend
   - Move to multi-region deployment
   - Add a database with read replicas if the app becomes stateful

3. **What breaks first**:
   - **AWS**: NAT Gateway throughput (45 Gbps limit) — unlikely for this app
   - **GCP**: VPC Connector instance count — increase max from 10
   - **Both**: If app becomes stateful, need a database layer

---

## 9. CI/CD Pipeline Design

- **Branch-based deployment**: `develop` → dev, `staging` → staging, `main` → prod
- **Concurrency control**: Only one deployment per environment at a time
- **Steps**: Build → Push Images → Terraform Plan → Apply → Smoke Test
- **Rollback**: Redeploy previous Git commit (`git revert` + push)
