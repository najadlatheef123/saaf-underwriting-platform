locals {
  name_prefix      = "${var.application}-${var.environment}"
  ecs_cluster_name = "${local.name_prefix}-ecs"
  ecs_service_name = "${local.name_prefix}-underwriting-agent"

  # Deterministic ARNs avoid IAM ↔ ECS circular dependency for GitHub deploy scoping.
  ecs_cluster_arn = "arn:aws:ecs:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:cluster/${local.ecs_cluster_name}"
  ecs_service_arn = "arn:aws:ecs:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:service/${local.ecs_cluster_name}/${local.ecs_service_name}"

  availability_zones = coalesce(
    var.availability_zones,
    slice(data.aws_availability_zones.available.names, 0, 2)
  )

  az_count = length(local.availability_zones)

  public_subnet_cidrs      = [for i in range(local.az_count) : cidrsubnet(var.vpc_cidr, 8, i)]
  private_app_subnet_cidrs = [for i in range(local.az_count) : cidrsubnet(var.vpc_cidr, 8, i + 10)]
  private_db_subnet_cidrs  = [for i in range(local.az_count) : cidrsubnet(var.vpc_cidr, 8, i + 20)]

  cloudwatch_log_groups = {
    ecs = {
      retention_in_days = var.log_retention_in_days
      kms_key_arn       = var.encrypt_cloudwatch_logs ? module.kms.key_arn : null
    }
  }

  ecs_environment_variables = {
    ENVIRONMENT = var.environment
    LOG_LEVEL   = var.log_level
    PORT        = tostring(var.app_port)
    AWS_REGION  = data.aws_region.current.name
    S3_BUCKET   = module.s3.bucket_id
  }

  ecs_secrets = [
    {
      name      = "DATABASE_URL"
      valueFrom = module.secrets_manager.secret_arns["database_url"]
    },
    {
      name      = "ANTHROPIC_API_KEY"
      valueFrom = module.secrets_manager.secret_arns["anthropic_api_key"]
    },
  ]
}
