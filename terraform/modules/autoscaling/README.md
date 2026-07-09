# Auto Scaling Module

Configures Application Auto Scaling for an ECS Fargate service.

## Purpose

Scales ECS task count based on workload demand using target tracking policies for:

- **CPU utilization** (default target: 70%)
- **Memory utilization** (default target: 80%)

Typical production bounds: min 2, max 10 tasks.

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
| [aws_appautoscaling_policy.cpu](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/appautoscaling_policy) | resource |
| [aws_appautoscaling_policy.memory](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/appautoscaling_policy) | resource |
| [aws_appautoscaling_target.ecs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/appautoscaling_target) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cluster_name | Name of the ECS cluster. | `string` | n/a | yes |
| name_prefix | Prefix applied to all resource names (e.g. saaf-dev). | `string` | n/a | yes |
| service_name | Name of the ECS service to scale. | `string` | n/a | yes |
| cpu_target_value | Target average CPU utilization percentage for target tracking. | `number` | `70` | no |
| max_capacity | Maximum number of tasks. | `number` | `10` | no |
| memory_target_value | Target average memory utilization percentage for target tracking. | `number` | `80` | no |
| min_capacity | Minimum number of tasks. | `number` | `2` | no |
| scale_in_cooldown | Cooldown period in seconds after a scale-in activity. | `number` | `300` | no |
| scale_out_cooldown | Cooldown period in seconds after a scale-out activity. | `number` | `60` | no |
| tags | Tags applied to all resources in this module. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| cpu_policy_arn | ARN of the CPU target tracking scaling policy. |
| memory_policy_arn | ARN of the memory target tracking scaling policy. |
| scalable_target_resource_id | Resource ID of the Application Auto Scaling scalable target. |

## Example Usage

```hcl
module "autoscaling" {
  source = "../../modules/autoscaling"

  name_prefix  = "saaf-dev"
  cluster_name = module.ecs_cluster.cluster_name
  service_name = module.ecs_service.service_name

  min_capacity = 2
  max_capacity = 10

  tags = {
    Environment = "dev"
  }
}
```

See [examples/basic](examples/basic/) for a standalone runnable example.
<!-- END_TF_DOCS -->
