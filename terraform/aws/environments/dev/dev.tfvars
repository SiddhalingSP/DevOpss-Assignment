# ============================================
# AWS DEV Environment
# ============================================
# Minimal resources, no auto-scaling, single instance
# Usage: terraform apply -var-file=environments/dev/dev.tfvars

environment = "dev"
region      = "us-east-1"
vpc_cidr    = "10.0.0.0/16"

# --- Backend (small) ---
backend_cpu           = 256
backend_memory        = 512
backend_desired_count = 1

# --- Frontend (small) ---
frontend_cpu           = 256
frontend_memory        = 512
frontend_desired_count = 1

# --- No auto-scaling in dev ---
enable_autoscaling = false
