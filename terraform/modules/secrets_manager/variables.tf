variable "name_prefix" {
  description = "Prefix applied to all resource names (e.g. saaf-dev)."
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN for secret encryption."
  type        = string
}

variable "secrets" {
  description = "Map of secret logical names to recovery window and description metadata."
  type = map(object({
    description             = string
    recovery_window_in_days = optional(number, 30)
  }))
  default = {
    database_url = {
      description             = "PostgreSQL connection string for the underwriting agent"
      recovery_window_in_days = 30
    }
    anthropic_api_key = {
      description             = "Anthropic API key for LLM calls"
      recovery_window_in_days = 30
    }
  }
}

variable "create_anthropic_key_placeholder" {
  description = "Create an initial Anthropic API key secret version (must be replaced manually after apply)."
  type        = bool
  default     = false
}

variable "anthropic_api_key_placeholder" {
  description = "Initial placeholder value for the Anthropic API key secret. Replace manually or via CI after apply."
  type        = string
  default     = "REPLACE_ME"
  sensitive   = true
}

variable "tags" {
  description = "Tags applied to all resources in this module."
  type        = map(string)
  default     = {}
}
