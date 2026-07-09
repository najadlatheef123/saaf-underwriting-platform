variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "us-east-1"
}

variable "application" {
  description = "Application name used in resource naming and tags."
  type        = string
  default     = "saaf"
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "dev"
}

variable "owner" {
  description = "Team or individual responsible for the infrastructure."
  type        = string
}

variable "repository" {
  description = "Source repository URL or identifier."
  type        = string
}

variable "cost_center" {
  description = "Cost allocation identifier."
  type        = string
  default     = ""
}

variable "additional_tags" {
  description = "Additional tags merged into the standard tag set."
  type        = map(string)
  default     = {}
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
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
  description = "Use a single NAT gateway (cost optimization for dev)."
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
  type    = number
  default = 8080
}

variable "health_check_path" {
  description = "ALB and container health check path."
  type        = string
  default     = "/readyz"
}

variable "ecs_cpu" {
  type    = number
  default = 512
}

variable "ecs_memory" {
  type    = number
  default = 1024
}

variable "ecs_desired_count" {
  type    = number
  default = 1
}

variable "ecs_min_capacity" {
  type    = number
  default = 1
}

variable "ecs_max_capacity" {
  type    = number
  default = 4
}

variable "ecs_deployment_minimum_healthy_percent" {
  type    = number
  default = 50
}

variable "enable_container_insights" {
  type    = bool
  default = false
}

variable "rds_instance_class" {
  type    = string
  default = "db.t4g.small"
}

variable "rds_multi_az" {
  type    = bool
  default = false
}

variable "rds_deletion_protection" {
  type    = bool
  default = false
}

variable "rds_skip_final_snapshot" {
  type    = bool
  default = true
}

variable "rds_performance_insights_enabled" {
  type    = bool
  default = false
}

variable "rds_cloudwatch_logs_exports" {
  type    = list(string)
  default = []
}

variable "github_repository" {
  type    = string
  default = null
}

variable "github_deploy_branches" {
  type    = list(string)
  default = ["main"]
}

variable "log_level" {
  type    = string
  default = "INFO"
}

variable "log_retention_in_days" {
  type    = number
  default = 14
}

variable "encrypt_cloudwatch_logs" {
  type    = bool
  default = false
}

variable "enable_alb_access_logs" {
  type    = bool
  default = false
}

variable "alb_access_logs_prefix" {
  type    = string
  default = "alb-access-logs"
}

variable "alb_deletion_protection" {
  type    = bool
  default = false
}

variable "enable_default_alarms" {
  type    = bool
  default = true
}

variable "s3_enable_versioning" {
  type    = bool
  default = false
}
