output "db_instance_arn" {
  description = "ARN of the RDS instance."
  value       = aws_db_instance.this.arn
}

output "db_instance_endpoint" {
  description = "Connection endpoint (hostname) for the RDS instance."
  value       = aws_db_instance.this.address
}

output "db_instance_port" {
  description = "Port on which the database accepts connections."
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Name of the default database."
  value       = var.database_name
}

output "db_subnet_group_name" {
  description = "Name of the DB subnet group."
  value       = aws_db_instance.this.db_subnet_group_name
}

output "database_url_secret_version_id" {
  description = "Version ID of the DATABASE_URL secret written by this module."
  value       = var.database_url_secret_id != null ? aws_secretsmanager_secret_version.database_url[0].version_id : null
}
