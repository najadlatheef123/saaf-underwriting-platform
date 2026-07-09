output "name_prefix" {
  value = module.stack.name_prefix
}

output "vpc_id" {
  value = module.stack.vpc_id
}

output "alb_dns_name" {
  value = module.stack.alb_dns_name
}

output "ecs_cluster_name" {
  value = module.stack.ecs_cluster_name
}

output "ecs_service_name" {
  value = module.stack.ecs_service_name
}

output "s3_bucket_name" {
  value = module.stack.s3_bucket_name
}

output "rds_endpoint" {
  value     = module.stack.rds_endpoint
  sensitive = true
}

output "github_actions_role_arn" {
  value = module.stack.github_actions_role_arn
}
