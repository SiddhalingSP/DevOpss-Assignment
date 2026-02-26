# ============================================
# GCP DEV Environment
# ============================================
# Minimal: scales to zero, single instance max
# Usage: terraform apply -var-file=environments/dev/dev.tfvars

environment = "dev"
region      = "us-central1"
subnet_cidr = "10.0.0.0/24"

# --- Backend (minimal, scales to zero) ---
backend_cpu           = "1"
backend_memory        = "512Mi"
backend_min_instances = 0
backend_max_instances = 1

# --- Frontend (minimal, scales to zero) ---
frontend_cpu           = "1"
frontend_memory        = "512Mi"
frontend_min_instances = 0
frontend_max_instances = 1
