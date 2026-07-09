# ECS Cluster Module

Creates an ECS cluster configured for AWS Fargate.

## Purpose

Provides the compute platform for the underwriting agent with:

- Container Insights (configurable)
- Fargate-only capacity provider strategy
- No EC2 or Fargate Spot — production Fargate standard launch type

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
| [aws_ecs_cluster.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_cluster) | resource |
| [aws_ecs_cluster_capacity_providers.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_cluster_capacity_providers) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cluster_name | Name of the ECS cluster. | `string` | n/a | yes |
| name_prefix | Prefix applied to all resource names (e.g. saaf-dev). | `string` | n/a | yes |
| capacity_providers | List of capacity providers to associate with the cluster. | `list(string)` | `["FARGATE", "FARGATE_SPOT"]` | no |
| default_capacity_provider_strategy | Default capacity provider strategy for the cluster. | `list(object({ capacity_provider = string, weight = number, base = optional(number, 0) }))` | see variables.tf | no |
| enable_container_insights | Enable CloudWatch Container Insights for the cluster. | `bool` | `true` | no |
| tags | Tags applied to all resources in this module. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| cluster_arn | ARN of the ECS cluster. |
| cluster_id | ID of the ECS cluster. |
| cluster_name | Name of the ECS cluster. |

## Example Usage

```hcl
module "ecs_cluster" {
  source = "../../modules/ecs_cluster"

  name_prefix  = "saaf-dev"
  cluster_name = "saaf-dev-cluster"

  enable_container_insights = true

  tags = {
    Environment = "dev"
  }
}
```

See [examples/basic](examples/basic/) for a standalone runnable example.
<!-- END_TF_DOCS -->
