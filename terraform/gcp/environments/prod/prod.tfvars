# ============================================
# GCP PROD Environment
# ============================================
# Full resources, always-on, high scaling limits
# Usage: terraform apply -var-file=environments/prod/prod.tfvars

environment = "prod"
region      = "us-central1"
subnet_cidr = "10.2.0.0/24"

# --- Backend (production-grade) ---
backend_cpu           = "2"
backend_memory        = "2Gi"
backend_min_instances = 2
backend_max_instances = 10

# --- Frontend (production-grade) ---
frontend_cpu           = "1"
frontend_memory        = "1Gi"
frontend_min_instances = 2
frontend_max_instances = 10
