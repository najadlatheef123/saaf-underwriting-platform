variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
}

variable "application" {
  description = "Application name used in resource naming and tags."
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev, staging, prod)."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging, or prod."
  }
}

variable "tags" {
  description = "Standard tags applied to all module resources."
  type        = map(string)
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "availability_zones" {
  description = "Availability zones for subnet placement."
  type        = list(string)
  default     = null
}

variable "enable_nat_gateway" {
  description = "Provision NAT gateways for private subnet egress."
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "Use a single NAT gateway instead of one per AZ."
  type        = bool
  default     = true
}

variable "acm_certificate_arn" {
  description = "ACM certificate ARN for the ALB HTTPS listener."
  type        = string
}

variable "container_image" {
  description = "Full ECR image URI. Repository must already exist."
  type        = string
  default     = ""
}

variable "ecr_repository_arn" {
  description = "ARN of the pre-existing ECR repository for IAM image-pull permissions."
  type        = string
  default     = null
}

variable "app_port" {
  description = "Application container and ALB target port."
  type        = number
  default     = 8080
}

variable "health_check_path" {
  description = "ALB and container health check path."
  type        = string
  default     = "/readyz"
}

variable "ecs_cpu" {
  description = "Fargate task CPU units."
  type        = number
  default     = 512
}

variable "ecs_memory" {
  description = "Fargate task memory in MiB."
  type        = number
  default     = 1024
}

variable "ecs_desired_count" {
  description = "Desired number of ECS tasks."
  type        = number
  default     = 1
}

variable "ecs_min_capacity" {
  description = "Minimum ECS task count for autoscaling."
  type        = number
  default     = 1
}

variable "ecs_max_capacity" {
  description = "Maximum ECS task count for autoscaling."
  type        = number
  default     = 4
}

variable "ecs_deployment_minimum_healthy_percent" {
  description = "Minimum healthy tasks during ECS deployments."
  type        = number
  default     = 100
}

variable "enable_container_insights" {
  description = "Enable ECS Container Insights (adds cost; enable in prod when dashboards exist)."
  type        = bool
  default     = false
}

variable "rds_instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t4g.small"
}

variable "rds_multi_az" {
  description = "Enable Multi-AZ for RDS."
  type        = bool
  default     = false
}

variable "rds_deletion_protection" {
  description = "Enable RDS deletion protection."
  type        = bool
  default     = false
}

variable "rds_skip_final_snapshot" {
  description = "Skip RDS final snapshot on destroy."
  type        = bool
  default     = true
}

variable "rds_performance_insights_enabled" {
  description = "Enable RDS Performance Insights."
  type        = bool
  default     = false
}

variable "rds_cloudwatch_logs_exports" {
  description = "RDS log exports to CloudWatch. Enable in prod for audit; costs apply."
  type        = list(string)
  default     = []
}

variable "github_repository" {
  description = "GitHub repository (org/repo) for OIDC deployment role trust."
  type        = string
  default     = null
}

variable "github_deploy_branches" {
  description = "Git branches allowed to assume the GitHub Actions deployment role."
  type        = list(string)
  default     = ["main"]
}

variable "log_level" {
  description = "Application log level."
  type        = string
  default     = "INFO"

  validation {
    condition     = contains(["DEBUG", "INFO", "WARNING", "ERROR", "CRITICAL"], var.log_level)
    error_message = "log_level must be a standard Python log level."
  }
}

variable "log_retention_in_days" {
  description = "CloudWatch log retention in days."
  type        = number
  default     = 14
}

variable "encrypt_cloudwatch_logs" {
  description = "Encrypt CloudWatch log groups with the application KMS key."
  type        = bool
  default     = false
}

variable "enable_alb_access_logs" {
  description = "Send ALB access logs to S3 (use a dedicated log bucket in production)."
  type        = bool
  default     = false
}

variable "alb_access_logs_prefix" {
  description = "S3 prefix for ALB access logs."
  type        = string
  default     = "alb-access-logs"
}

variable "alb_deletion_protection" {
  description = "Enable ALB deletion protection."
  type        = bool
  default     = false
}

variable "enable_default_alarms" {
  description = "Create CloudWatch alarms for ECS CPU and ALB 5xx."
  type        = bool
  default     = true
}

variable "s3_enable_versioning" {
  description = "Enable S3 bucket versioning for document storage."
  type        = bool
  default     = false
}
