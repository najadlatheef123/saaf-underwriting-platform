variable "name_prefix" {
  description = "Prefix applied to all resource names (e.g. saaf-dev)."
  type        = string
}

variable "ecr_repository_arn" {
  description = "ARN of the pre-existing ECR repository for task execution role image-pull permissions."
  type        = string
  default     = null
}

variable "s3_bucket_arn" {
  description = "ARN of the S3 document bucket for task role permissions."
  type        = string
  default     = null
}

variable "secrets_manager_arns" {
  description = "ARNs of Secrets Manager secrets accessible by the ECS task execution role."
  type        = list(string)
  default     = []
}

variable "execution_kms_key_arns" {
  description = "KMS key ARNs the task execution role may decrypt (secrets, logs)."
  type        = list(string)
  default     = []
}

variable "task_kms_key_arns" {
  description = "KMS key ARNs the task role may use (typically S3 CMK only)."
  type        = list(string)
  default     = []
}

variable "cloudwatch_log_group_arns" {
  description = "CloudWatch log group ARNs the task execution role may write to."
  type        = list(string)
  default     = []
}

variable "github_oidc_provider_arn" {
  description = "ARN of the GitHub Actions OIDC provider. Auto-looked up when null and github_repository is set."
  type        = string
  default     = null
}

variable "github_repository" {
  description = "GitHub repository in org/repo format allowed to assume the deployment role."
  type        = string
  default     = null

  validation {
    condition     = var.github_repository == null || can(regex("^[\\w.-]+/[\\w.-]+$", var.github_repository))
    error_message = "github_repository must be in org/repo format."
  }
}

variable "github_deploy_branches" {
  description = "Git branches permitted to assume the GitHub Actions deployment role."
  type        = list(string)
  default     = ["main"]
}

variable "ecs_cluster_arn" {
  description = "ARN of the ECS cluster scoped for GitHub Actions deploy permissions."
  type        = string
  default     = null
}

variable "ecs_service_arn" {
  description = "ARN of the ECS service scoped for GitHub Actions deploy permissions."
  type        = string
  default     = null
}

variable "ses_identity_arn" {
  description = "SES identity ARN for SendEmail permissions. Omit until SES is provisioned in IaC."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to all resources in this module."
  type        = map(string)
  default     = {}
}
