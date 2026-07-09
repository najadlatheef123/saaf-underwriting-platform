module "stack" {
  source = "../../modules/stack"

  aws_region         = var.aws_region
  application        = var.application
  environment        = var.environment
  tags               = local.default_tags
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones

  enable_nat_gateway = var.enable_nat_gateway
  single_nat_gateway = var.single_nat_gateway

  acm_certificate_arn = var.acm_certificate_arn
  container_image     = var.container_image
  ecr_repository_arn  = var.ecr_repository_arn

  app_port          = var.app_port
  health_check_path = var.health_check_path

  ecs_cpu                                = var.ecs_cpu
  ecs_memory                             = var.ecs_memory
  ecs_desired_count                      = var.ecs_desired_count
  ecs_min_capacity                       = var.ecs_min_capacity
  ecs_max_capacity                       = var.ecs_max_capacity
  ecs_deployment_minimum_healthy_percent = var.ecs_deployment_minimum_healthy_percent
  enable_container_insights              = var.enable_container_insights

  rds_instance_class               = var.rds_instance_class
  rds_multi_az                     = var.rds_multi_az
  rds_deletion_protection          = var.rds_deletion_protection
  rds_skip_final_snapshot          = var.rds_skip_final_snapshot
  rds_performance_insights_enabled = var.rds_performance_insights_enabled
  rds_cloudwatch_logs_exports      = var.rds_cloudwatch_logs_exports

  github_repository      = var.github_repository
  github_deploy_branches = var.github_deploy_branches

  log_level               = var.log_level
  log_retention_in_days   = var.log_retention_in_days
  encrypt_cloudwatch_logs = var.encrypt_cloudwatch_logs

  enable_alb_access_logs  = var.enable_alb_access_logs
  alb_access_logs_prefix  = var.alb_access_logs_prefix
  alb_deletion_protection = var.alb_deletion_protection

  enable_default_alarms = var.enable_default_alarms
  s3_enable_versioning  = var.s3_enable_versioning
}
