variable "name_prefix" {
  description = "Prefix applied to all resource names (e.g. saaf-dev)."
  type        = string
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.bucket_name))
    error_message = "bucket_name must be a valid S3 bucket name (3-63 chars, lowercase)."
  }
}

variable "kms_key_arn" {
  description = "KMS key ARN for server-side encryption."
  type        = string
}

variable "enable_versioning" {
  description = "Enable bucket versioning."
  type        = bool
  default     = false
}

variable "lifecycle_transition_days" {
  description = "Days before objects transition to infrequent access storage."
  type        = number
  default     = 90
}

variable "lifecycle_expiration_days" {
  description = "Days before noncurrent versions expire. Set to 0 to disable."
  type        = number
  default     = 365
}

variable "enable_alb_access_logs" {
  description = "Allow ELB service account to write ALB access logs to this bucket."
  type        = bool
  default     = false
}

variable "alb_access_logs_prefix" {
  description = "S3 prefix used for ALB access log delivery."
  type        = string
  default     = "alb-access-logs"
}

variable "prevent_destroy" {
  description = "Prevent accidental bucket destruction."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to all resources in this module."
  type        = map(string)
  default     = {}
}
