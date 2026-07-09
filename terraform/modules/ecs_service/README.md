# ECS Service Module

Deploys the underwriting agent as an ECS Fargate service behind an ALB.

## Purpose

Runs the containerized application with production deployment practices:

- Fargate task definition (awsvpc networking)
- ECS service registered with ALB target group
- Secrets injected from Secrets Manager
- CloudWatch Logs via `awslogs` driver
- Container-level liveness check on `/healthz`
- Deployment circuit breaker with automatic rollback
- `desired_count` managed by Application Auto Scaling (ignored after initial set)

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5.0 |
| aws | ~> 5.0 |

## Providers

| Name | Version |
|------|---------|
| aws | ~> 5.0 |

## Resources

| Name | Type |
|------|------|
| [aws_ecs_service.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_service) | resource |
| [aws_ecs_task_definition.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_task_definition) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cluster_arn | ARN of the ECS cluster. | `string` | n/a | yes |
| container_image | Container image URI (typically ECR repository URL with tag). | `string` | n/a | yes |
| log_group_name | CloudWatch log group name for container logs. | `string` | n/a | yes |
| name_prefix | Prefix applied to all resource names (e.g. saaf-dev). | `string` | n/a | yes |
| security_group_ids | Security group IDs attached to ECS tasks. | `list(string)` | n/a | yes |
| service_name | Name of the ECS service. | `string` | n/a | yes |
| subnet_ids | Private subnet IDs for ECS task placement. | `list(string)` | n/a | yes |
| target_group_arn | ARN of the ALB target group to register tasks with. | `string` | n/a | yes |
| task_execution_role_arn | ARN of the ECS task execution role. | `string` | n/a | yes |
| task_role_arn | ARN of the ECS task role. | `string` | n/a | yes |
| container_health_check_path | Container-level liveness health check path. | `string` | `"/healthz"` | no |
| container_port | Port exposed by the container. | `number` | `8080` | no |
| cpu | Fargate task CPU units. | `number` | `512` | no |
| cpu_architecture | CPU architecture for Fargate tasks. | `string` | `"X86_64"` | no |
| database_url_secret_version_id | Ensures DATABASE_URL secret is populated before service creation. | `string` | `null` | no |
| deployment_circuit_breaker_enable | Enable ECS deployment circuit breaker. | `bool` | `true` | no |
| deployment_circuit_breaker_rollback | Automatically roll back failed deployments. | `bool` | `true` | no |
| deployment_minimum_healthy_percent | Minimum healthy percent during deployments. | `number` | `100` | no |
| desired_count | Desired number of running tasks. | `number` | `2` | no |
| environment_variables | Plaintext environment variables for the container. | `map(string)` | `{}` | no |
| health_check_grace_period_seconds | Grace period before health checks count toward task stability. | `number` | `60` | no |
| memory | Fargate task memory in MiB. | `number` | `1024` | no |
| secrets | Secrets injected from Secrets Manager or SSM Parameter Store. | `list(object({ name = string, valueFrom = string }))` | `[]` | no |
| tags | Tags applied to all resources in this module. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| service_arn | ARN of the ECS service. |
| service_id | ID of the ECS service. |
| service_name | Name of the ECS service. |
| task_definition_arn | ARN of the active task definition. |
| task_definition_family | Family name of the task definition. |

## Example Usage

```hcl
module "ecs_service" {
  source = "../../modules/ecs_service"

  name_prefix  = "saaf-dev"
  service_name = "saaf-dev-underwriting-agent"
  cluster_arn  = module.ecs_cluster.cluster_arn

  subnet_ids         = module.vpc.private_app_subnet_ids
  security_group_ids = [module.security_groups.ecs_security_group_id]
  target_group_arn   = module.alb.target_group_arn

  task_execution_role_arn = module.iam.ecs_task_execution_role_arn
  task_role_arn           = module.iam.ecs_task_role_arn

  container_image = "${var.ecr_repository_url}:latest"
  log_group_name  = module.cloudwatch.log_group_names["ecs"]

  secrets = [
    {
      name      = "DATABASE_URL"
      valueFrom = module.secrets_manager.secret_arns["database_url"]
    },
  ]

  database_url_secret_version_id = module.rds.database_url_secret_version_id

  tags = {
    Environment = "dev"
  }
}
```

See [examples/basic](examples/basic/) for a standalone runnable example.
<!-- END_TF_DOCS -->
