output "name_prefix" {
  description = "Standard resource name prefix for this environment."
  value       = local.name_prefix
}

output "vpc_id" {
  description = "ID of the VPC."
  value       = module.vpc.vpc_id
}

output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer."
  value       = module.alb.load_balancer_dns_name
}

output "ecs_cluster_name" {
  description = "Name of the ECS cluster."
  value       = module.ecs_service.cluster_name
}

output "ecs_service_name" {
  description = "Name of the ECS service."
  value       = module.ecs_service.service_name
}

output "s3_bucket_name" {
  description = "Name of the document storage bucket."
  value       = module.s3.bucket_id
}

output "rds_endpoint" {
  description = "RDS instance connection endpoint."
  value       = module.rds.db_instance_endpoint
  sensitive   = true
}

output "kms_key_arn" {
  description = "Application KMS key ARN."
  value       = module.kms.key_arn
}

output "github_actions_role_arn" {
  description = "GitHub Actions deployment role ARN (null if OIDC deploy disabled)."
  value       = module.iam.github_actions_role_arn
}
