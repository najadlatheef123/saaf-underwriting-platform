module "vpc" {
  source = "../vpc"

  name_prefix              = local.name_prefix
  vpc_cidr                 = var.vpc_cidr
  availability_zones       = local.availability_zones
  public_subnet_cidrs      = local.public_subnet_cidrs
  private_app_subnet_cidrs = local.private_app_subnet_cidrs
  private_db_subnet_cidrs  = local.private_db_subnet_cidrs
  enable_nat_gateway       = var.enable_nat_gateway
  single_nat_gateway       = var.single_nat_gateway
  tags                     = var.tags
}

module "kms" {
  source = "../kms"

  name_prefix             = local.name_prefix
  deletion_window_in_days = var.environment == "prod" ? 30 : 7
  tags                    = var.tags
}

module "security_groups" {
  source = "../security_groups"

  name_prefix = local.name_prefix
  vpc_id      = module.vpc.vpc_id
  app_port    = var.app_port
  tags        = var.tags
}

module "s3" {
  source = "../s3"

  name_prefix            = local.name_prefix
  bucket_name            = "${local.name_prefix}-documents-${data.aws_caller_identity.current.account_id}"
  kms_key_arn            = module.kms.key_arn
  enable_versioning      = var.s3_enable_versioning
  enable_alb_access_logs = var.enable_alb_access_logs
  alb_access_logs_prefix = var.alb_access_logs_prefix
  tags                   = var.tags
}

module "secrets_manager" {
  source = "../secrets_manager"

  name_prefix                      = local.name_prefix
  kms_key_arn                      = module.kms.key_arn
  create_anthropic_key_placeholder = false
  tags                             = var.tags
}

module "rds" {
  source = "../rds"

  name_prefix                  = local.name_prefix
  subnet_ids                   = module.vpc.private_db_subnet_ids
  security_group_ids           = [module.security_groups.rds_security_group_id]
  kms_key_arn                  = module.kms.key_arn
  database_url_secret_id       = module.secrets_manager.secret_ids["database_url"]
  instance_class               = var.rds_instance_class
  multi_az                     = var.rds_multi_az
  deletion_protection          = var.rds_deletion_protection
  skip_final_snapshot          = var.rds_skip_final_snapshot
  performance_insights_enabled = var.rds_performance_insights_enabled
  cloudwatch_logs_exports      = var.rds_cloudwatch_logs_exports
  tags                         = var.tags
}

module "alb" {
  source = "../alb"

  name_prefix                = local.name_prefix
  vpc_id                     = module.vpc.vpc_id
  subnet_ids                 = module.vpc.public_subnet_ids
  security_group_ids         = [module.security_groups.alb_security_group_id]
  certificate_arn            = var.acm_certificate_arn
  target_port                = var.app_port
  health_check_path          = var.health_check_path
  enable_deletion_protection = var.alb_deletion_protection
  enable_access_logs         = var.enable_alb_access_logs
  access_logs_bucket         = var.enable_alb_access_logs ? module.s3.bucket_id : null
  access_logs_prefix         = var.alb_access_logs_prefix
  tags                       = var.tags
}

module "cloudwatch" {
  source = "../cloudwatch"

  name_prefix           = local.name_prefix
  log_groups            = local.cloudwatch_log_groups
  enable_default_alarms = var.enable_default_alarms
  ecs_cluster_name      = local.ecs_cluster_name
  ecs_service_name      = local.ecs_service_name
  alb_arn_suffix        = module.alb.load_balancer_arn_suffix
  create_sns_topic      = false
  tags                  = var.tags
}

module "iam" {
  source = "../iam"

  name_prefix               = local.name_prefix
  ecr_repository_arn        = var.ecr_repository_arn
  s3_bucket_arn             = module.s3.bucket_arn
  secrets_manager_arns      = values(module.secrets_manager.secret_arns)
  execution_kms_key_arns    = [module.kms.key_arn]
  task_kms_key_arns         = [module.kms.key_arn]
  cloudwatch_log_group_arns = [module.cloudwatch.log_group_arns["ecs"]]
  github_repository         = var.github_repository
  github_deploy_branches    = var.github_deploy_branches
  ecs_cluster_arn           = local.ecs_cluster_arn
  ecs_service_arn           = local.ecs_service_arn
  tags                      = var.tags
}

module "ecs_service" {
  source = "../ecs_service"

  name_prefix                        = local.name_prefix
  cluster_name                       = local.ecs_cluster_name
  enable_container_insights          = var.enable_container_insights
  service_name                       = local.ecs_service_name
  subnet_ids                         = module.vpc.private_app_subnet_ids
  security_group_ids                 = [module.security_groups.ecs_security_group_id]
  target_group_arn                   = module.alb.target_group_arn
  task_execution_role_arn            = module.iam.ecs_task_execution_role_arn
  task_role_arn                      = module.iam.ecs_task_role_arn
  container_image                    = var.container_image
  container_port                     = var.app_port
  container_health_check_path        = var.health_check_path
  cpu                                = var.ecs_cpu
  memory                             = var.ecs_memory
  desired_count                      = var.ecs_desired_count
  log_group_name                     = module.cloudwatch.log_group_names["ecs"]
  environment_variables              = local.ecs_environment_variables
  secrets                            = local.ecs_secrets
  database_url_secret_version_id     = module.rds.database_url_secret_version_id
  deployment_minimum_healthy_percent = var.ecs_deployment_minimum_healthy_percent
  tags                               = var.tags
}

module "autoscaling" {
  count  = var.ecs_min_capacity < var.ecs_max_capacity ? 1 : 0
  source = "../autoscaling"

  name_prefix  = local.name_prefix
  cluster_name = module.ecs_service.cluster_name
  service_name = module.ecs_service.service_name
  min_capacity = var.ecs_min_capacity
  max_capacity = var.ecs_max_capacity
  tags         = var.tags
}
