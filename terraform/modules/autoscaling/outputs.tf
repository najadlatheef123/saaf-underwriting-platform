output "scalable_target_resource_id" {
  description = "Resource ID of the Application Auto Scaling scalable target."
  value       = aws_appautoscaling_target.ecs.resource_id
}

output "cpu_policy_arn" {
  description = "ARN of the CPU target tracking scaling policy."
  value       = aws_appautoscaling_policy.cpu.arn
}
