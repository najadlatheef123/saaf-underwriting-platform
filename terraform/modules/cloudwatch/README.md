# CloudWatch Module

Creates CloudWatch log groups and optional metric alarms.

## Purpose

Provides operational observability resources:

- Configurable log groups (ECS, ALB, etc.)
- Optional KMS encryption per log group
- Configurable retention periods per environment
- Extensible alarm definitions via variables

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
| [aws_cloudwatch_log_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group) | resource |
| [aws_cloudwatch_metric_alarm.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_metric_alarm) | resource |
| [aws_sns_topic.alarms](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sns_topic) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name_prefix | Prefix applied to all resource names (e.g. saaf-dev). | `string` | n/a | yes |
| alarm_actions | Additional SNS topic or Lambda ARNs for alarm actions. | `list(string)` | `[]` | no |
| alarms | CloudWatch alarm definitions keyed by logical name. | `map(object({ description = string, comparison_operator = string, evaluation_periods = number, metric_name = string, namespace = string, period = number, statistic = string, threshold = number, treat_missing_data = optional(string, "missing"), dimensions = optional(map(string), {}) }))` | `{}` | no |
| alb_arn_suffix | ALB ARN suffix for default 5xx alarm dimensions. | `string` | `null` | no |
| create_sns_topic | Create an SNS topic for alarm notifications. | `bool` | `false` | no |
| ecs_cluster_name | ECS cluster name for default CPU alarm dimensions. | `string` | `null` | no |
| ecs_service_name | ECS service name for default CPU alarm dimensions. | `string` | `null` | no |
| enable_default_alarms | Create default operational alarms for ECS and ALB. | `bool` | `true` | no |
| log_groups | Map of log group logical names to retention and KMS settings. | `map(object({ retention_in_days = number, kms_key_arn = optional(string) }))` | see variables.tf | no |
| sns_kms_key_arn | Optional KMS key for SNS topic encryption. | `string` | `null` | no |
| tags | Tags applied to all resources in this module. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| alarm_arns | Map of logical alarm name to CloudWatch alarm ARN. |
| log_group_arns | Map of logical name to CloudWatch log group ARN. |
| log_group_names | Map of logical name to CloudWatch log group name. |
| sns_topic_arn | ARN of the SNS topic created for alarms (null if disabled). |

## Example Usage

```hcl
module "cloudwatch" {
  source = "../../modules/cloudwatch"

  name_prefix = "saaf-dev"

  log_groups = {
    ecs = {
      retention_in_days = 30
      kms_key_arn       = module.kms.cloudwatch_key_arn
    }
  }

  ecs_cluster_name = module.ecs_cluster.cluster_name
  ecs_service_name = module.ecs_service.service_name
  alb_arn_suffix   = module.alb.load_balancer_arn_suffix

  tags = {
    Environment = "dev"
  }
}
```

See [examples/basic](examples/basic/) for a standalone runnable example.
<!-- END_TF_DOCS -->
