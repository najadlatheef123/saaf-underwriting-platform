variable "name_prefix" {
  description = "Prefix applied to all resource names (e.g. saaf-dev)."
  type        = string
}

variable "deletion_window_in_days" {
  description = "Waiting period before KMS key deletion (7–30 days)."
  type        = number
  default     = 30

  validation {
    condition     = var.deletion_window_in_days >= 7 && var.deletion_window_in_days <= 30
    error_message = "deletion_window_in_days must be between 7 and 30."
  }
}

variable "additional_key_policy_statements" {
  description = "Additional IAM policy statements merged into the KMS key policy."
  type        = list(any)
  default     = []
}

variable "tags" {
  description = "Tags applied to all resources in this module."
  type        = map(string)
  default     = {}
}
