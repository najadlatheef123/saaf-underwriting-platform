output "secret_arns" {
  description = "Map of logical secret name to Secrets Manager ARN."
  value       = { for key, secret in aws_secretsmanager_secret.this : key => secret.arn }
}

output "secret_names" {
  description = "Map of logical secret name to full secret name in Secrets Manager."
  value       = { for key, secret in aws_secretsmanager_secret.this : key => secret.name }
}

output "secret_ids" {
  description = "Map of logical secret name to Secrets Manager secret ID."
  value       = { for key, secret in aws_secretsmanager_secret.this : key => secret.id }
}
