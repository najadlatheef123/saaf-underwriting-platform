variable "name_prefix" {
  description = "Prefix applied to all resource names (e.g. saaf-dev)."
  type        = string
}

variable "subnet_ids" {
  description = "Private database subnet IDs for the DB subnet group."
  type        = list(string)
}

variable "security_group_ids" {
  description = "Security group IDs attached to the RDS instance."
  type        = list(string)
}

variable "kms_key_arn" {
  description = "KMS key ARN for storage encryption."
  type        = string
}

variable "database_url_secret_id" {
  description = "Secrets Manager secret ID where the DATABASE_URL connection string will be stored."
  type        = string
  default     = null
}

variable "engine_version" {
  description = "PostgreSQL engine version."
  type        = string
  default     = "16.4"
}

variable "instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t4g.medium"
}

variable "allocated_storage" {
  description = "Initial allocated storage in GiB."
  type        = number
  default     = 20
}

variable "max_allocated_storage" {
  description = "Maximum storage for autoscaling (GiB). Set to 0 to disable."
  type        = number
  default     = 100
}

variable "database_name" {
  description = "Name of the default database."
  type        = string
  default     = "saaf"
}

variable "master_username" {
  description = "Master username for the database."
  type        = string
  default     = "saaf"
}

variable "multi_az" {
  description = "Enable Multi-AZ deployment."
  type        = bool
  default     = true
}

variable "backup_retention_period" {
  description = "Number of days to retain automated backups."
  type        = number
  default     = 7
}

variable "backup_window" {
  description = "Preferred backup window in UTC."
  type        = string
  default     = "03:00-04:00"
}

variable "maintenance_window" {
  description = "Preferred maintenance window in UTC."
  type        = string
  default     = "sun:04:00-sun:05:00"
}

variable "deletion_protection" {
  description = "Enable deletion protection."
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot on destroy (use false in production)."
  type        = bool
  default     = false
}

variable "performance_insights_enabled" {
  description = "Enable Performance Insights."
  type        = bool
  default     = true
}

variable "performance_insights_retention_period" {
  description = "Performance Insights retention period in days."
  type        = number
  default     = 7
}

variable "auto_minor_version_upgrade" {
  description = "Enable automatic minor version upgrades."
  type        = bool
  default     = true
}

variable "cloudwatch_logs_exports" {
  description = "PostgreSQL log types to export to CloudWatch. Empty disables exports (recommended for dev)."
  type        = list(string)
  default     = []
}

variable "prevent_destroy" {
  description = "Prevent accidental RDS instance destruction."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to all resources in this module."
  type        = map(string)
  default     = {}
}
