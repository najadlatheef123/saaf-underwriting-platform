output "scalable_target_resource_id" {
  value = module.autoscaling.scalable_target_resource_id
}

output "cpu_policy_arn" {
  value = module.autoscaling.cpu_policy_arn
}

output "memory_policy_arn" {
  value = module.autoscaling.memory_policy_arn
}
