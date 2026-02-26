# ============================================
# AWS Compute Module — Variables
# ============================================

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

# --- Networking inputs ---
variable "private_subnet_ids" {
  description = "List of private subnet IDs for ECS tasks"
  type        = list(string)
}

variable "backend_security_group_id" {
  description = "Security group ID for the backend"
  type        = string
}

variable "frontend_security_group_id" {
  description = "Security group ID for the frontend"
  type        = string
}

variable "backend_target_group_arn" {
  description = "Target group ARN for the backend"
  type        = string
}

variable "frontend_target_group_arn" {
  description = "Target group ARN for the frontend"
  type        = string
}

# --- Backend resources ---
variable "backend_cpu" {
  description = "CPU units for backend task (256, 512, 1024, etc.)"
  type        = number
  default     = 256
}

variable "backend_memory" {
  description = "Memory in MB for backend task"
  type        = number
  default     = 512
}

variable "backend_desired_count" {
  description = "Number of backend task instances"
  type        = number
  default     = 1
}

# --- Frontend resources ---
variable "frontend_cpu" {
  description = "CPU units for frontend task"
  type        = number
  default     = 256
}

variable "frontend_memory" {
  description = "Memory in MB for frontend task"
  type        = number
  default     = 512
}

variable "frontend_desired_count" {
  description = "Number of frontend task instances"
  type        = number
  default     = 1
}

# --- Auto-scaling ---
variable "enable_autoscaling" {
  description = "Enable auto-scaling (recommended for prod only)"
  type        = bool
  default     = false
}

variable "min_capacity" {
  description = "Minimum number of tasks when auto-scaling"
  type        = number
  default     = 1
}

variable "max_capacity" {
  description = "Maximum number of tasks when auto-scaling"
  type        = number
  default     = 4
}

# --- Logging ---
variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 14
}
