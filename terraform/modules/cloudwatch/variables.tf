variable "name_prefix" {
  description = "Prefix applied to all resource names (e.g. saaf-dev)."
  type        = string
}

variable "log_groups" {
  description = "Map of log group logical names to retention and KMS settings."
  type = map(object({
    retention_in_days = number
    kms_key_arn       = optional(string)
  }))
  default = {
    ecs = {
      retention_in_days = 30
    }
  }
}

variable "alarms" {
  description = "CloudWatch alarm definitions keyed by logical name."
  type = map(object({
    description         = string
    comparison_operator = string
    evaluation_periods  = number
    metric_name         = string
    namespace           = string
    period              = number
    statistic           = string
    threshold           = number
    treat_missing_data  = optional(string, "missing")
    dimensions          = optional(map(string), {})
  }))
  default = {}
}

variable "enable_default_alarms" {
  description = "Create default operational alarms for ECS and ALB."
  type        = bool
  default     = true
}

variable "ecs_cluster_name" {
  description = "ECS cluster name for default CPU alarm dimensions."
  type        = string
  default     = null
}

variable "ecs_service_name" {
  description = "ECS service name for default CPU alarm dimensions."
  type        = string
  default     = null
}

variable "alb_arn_suffix" {
  description = "ALB ARN suffix for default 5xx alarm dimensions."
  type        = string
  default     = null
}

variable "create_sns_topic" {
  description = "Create an SNS topic for alarm notifications."
  type        = bool
  default     = false
}

variable "sns_kms_key_arn" {
  description = "Optional KMS key for SNS topic encryption."
  type        = string
  default     = null
}

variable "alarm_actions" {
  description = "Additional SNS topic or Lambda ARNs for alarm actions."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to all resources in this module."
  type        = map(string)
  default     = {}
}
