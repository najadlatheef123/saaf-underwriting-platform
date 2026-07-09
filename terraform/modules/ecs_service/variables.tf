variable "name_prefix" {
  description = "Prefix applied to all resource names (e.g. saaf-dev)."
  type        = string
}

variable "cluster_name" {
  description = "Name of the ECS cluster."
  type        = string
}

variable "enable_container_insights" {
  description = "Enable Container Insights on the ECS cluster."
  type        = bool
  default     = false
}

variable "service_name" {
  description = "Name of the ECS service."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs for ECS task placement."
  type        = list(string)
}

variable "security_group_ids" {
  description = "Security group IDs attached to ECS tasks."
  type        = list(string)
}

variable "target_group_arn" {
  description = "ARN of the ALB target group to register tasks with."
  type        = string
}

variable "task_execution_role_arn" {
  description = "ARN of the ECS task execution role."
  type        = string
}

variable "task_role_arn" {
  description = "ARN of the ECS task role."
  type        = string
}

variable "container_image" {
  description = "Container image URI (typically ECR repository URL with tag)."
  type        = string
}

variable "container_port" {
  description = "Port exposed by the container."
  type        = number
  default     = 8080
}

variable "cpu" {
  description = "Fargate task CPU units."
  type        = number
  default     = 512
}

variable "memory" {
  description = "Fargate task memory in MiB."
  type        = number
  default     = 1024
}

variable "desired_count" {
  description = "Desired number of running tasks."
  type        = number
  default     = 2
}

variable "log_group_name" {
  description = "CloudWatch log group name for container logs."
  type        = string
}

variable "environment_variables" {
  description = "Plaintext environment variables for the container."
  type        = map(string)
  default     = {}
}

variable "secrets" {
  description = "Secrets injected from Secrets Manager or SSM Parameter Store."
  type = list(object({
    name      = string
    valueFrom = string
  }))
  default = []
}

variable "health_check_grace_period_seconds" {
  description = "Grace period before health checks count toward task stability."
  type        = number
  default     = 60
}

variable "deployment_circuit_breaker_enable" {
  description = "Enable ECS deployment circuit breaker."
  type        = bool
  default     = true
}

variable "deployment_circuit_breaker_rollback" {
  description = "Automatically roll back failed deployments."
  type        = bool
  default     = true
}

variable "deployment_minimum_healthy_percent" {
  description = "Minimum healthy percent during deployments."
  type        = number
  default     = 100
}

variable "container_health_check_path" {
  description = "Container-level liveness health check path."
  type        = string
  default     = "/readyz"
}

variable "cpu_architecture" {
  description = "CPU architecture for Fargate tasks."
  type        = string
  default     = "X86_64"
}

variable "database_url_secret_version_id" {
  description = "Ensures DATABASE_URL secret is populated before service creation."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to all resources in this module."
  type        = map(string)
  default     = {}
}
