variable "name_prefix" {
  description = "Prefix applied to all resource names (e.g. saaf-dev)."
  type        = string
}

variable "cluster_name" {
  description = "Name of the ECS cluster."
  type        = string
}

variable "service_name" {
  description = "Name of the ECS service to scale."
  type        = string
}

variable "min_capacity" {
  description = "Minimum number of tasks."
  type        = number
  default     = 2
}

variable "max_capacity" {
  description = "Maximum number of tasks."
  type        = number
  default     = 10
}

variable "cpu_target_value" {
  description = "Target average CPU utilization percentage for target tracking."
  type        = number
  default     = 70
}

variable "memory_target_value" {
  description = "Target average memory utilization percentage for target tracking."
  type        = number
  default     = 80
}

variable "scale_in_cooldown" {
  description = "Cooldown period in seconds after a scale-in activity."
  type        = number
  default     = 300
}

variable "scale_out_cooldown" {
  description = "Cooldown period in seconds after a scale-out activity."
  type        = number
  default     = 60
}

variable "tags" {
  description = "Tags applied to all resources in this module."
  type        = map(string)
  default     = {}
}
