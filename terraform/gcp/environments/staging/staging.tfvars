# ============================================
# GCP STAGING Environment
# ============================================
# Mid-range, always-on with 1 instance
# Usage: terraform apply -var-file=environments/staging/staging.tfvars

environment = "staging"
region      = "us-central1"
subnet_cidr = "10.1.0.0/24"

# --- Backend ---
backend_cpu           = "1"
backend_memory        = "1Gi"
backend_min_instances = 1
backend_max_instances = 3

# --- Frontend ---
frontend_cpu           = "1"
frontend_memory        = "1Gi"
frontend_min_instances = 1
frontend_max_instances = 3
