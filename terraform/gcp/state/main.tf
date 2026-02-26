# ============================================
# Terraform State Backend — GCP
# ============================================
# Run this ONCE manually before all other Terraform:
#   cd terraform/gcp/state
#   terraform init
#   terraform apply
# ============================================

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# --- Variables ---
variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
}

variable "project_name" {
  description = "Project name prefix"
  type        = string
  default     = "devops-assignment"
}

# --- GCS Bucket for Terraform State ---
resource "google_storage_bucket" "terraform_state" {
  name     = "${var.project_name}-tf-state-gcp"
  location = var.region
  project  = var.project_id

  # Enable versioning for state history
  versioning {
    enabled = true
  }

  # Prevent accidental deletion
  lifecycle {
    prevent_destroy = true
  }

  # Uniform bucket-level access (recommended)
  uniform_bucket_level_access = true

  labels = {
    project   = var.project_name
    managedby = "terraform"
  }
}

# --- Outputs ---
output "state_bucket_name" {
  description = "GCS bucket name for Terraform state"
  value       = google_storage_bucket.terraform_state.name
}
