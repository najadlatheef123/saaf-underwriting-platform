output "key_arn" {
  description = "ARN of the application KMS key."
  value       = aws_kms_key.app.arn
}

output "key_id" {
  description = "ID of the application KMS key."
  value       = aws_kms_key.app.key_id
}

# Compatibility aliases — one key encrypts all services in this stack.
output "rds_key_arn" {
  description = "KMS key ARN for RDS (same as key_arn)."
  value       = aws_kms_key.app.arn
}

output "s3_key_arn" {
  description = "KMS key ARN for S3 (same as key_arn)."
  value       = aws_kms_key.app.arn
}

output "secrets_key_arn" {
  description = "KMS key ARN for Secrets Manager (same as key_arn)."
  value       = aws_kms_key.app.arn
}

output "cloudwatch_key_arn" {
  description = "KMS key ARN for CloudWatch Logs (same as key_arn)."
  value       = aws_kms_key.app.arn
}
