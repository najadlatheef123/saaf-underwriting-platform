output "log_group_names" {
  description = "Map of logical name to CloudWatch log group name."
  value       = { for key, lg in aws_cloudwatch_log_group.this : key => lg.name }
}

output "log_group_arns" {
  description = "Map of logical name to CloudWatch log group ARN."
  value       = { for key, lg in aws_cloudwatch_log_group.this : key => lg.arn }
}

output "alarm_arns" {
  description = "Map of logical alarm name to CloudWatch alarm ARN."
  value       = { for key, alarm in aws_cloudwatch_metric_alarm.this : key => alarm.arn }
}

output "sns_topic_arn" {
  description = "ARN of the SNS topic created for alarms (null if disabled)."
  value       = var.create_sns_topic ? aws_sns_topic.alarms[0].arn : null
}
