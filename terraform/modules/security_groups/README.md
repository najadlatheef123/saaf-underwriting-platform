# Security Groups Module

Creates least-privilege security groups for the ALB, ECS tasks, and RDS PostgreSQL instance.

## Purpose

Enforces the platform network segmentation model:

| Source | Destination | Port | Purpose |
|--------|-------------|------|---------|
| Internet | ALB | 443 | HTTPS ingress |
| ALB | ECS | 8080 | Application traffic |
| ECS | RDS | 5432 | Database access |
| ECS | Internet | 443 | AWS APIs / external HTTPS |
| ECS | VPC | 53/udp | DNS resolution |

All other traffic is denied by default.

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
| [aws_security_group.alb](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [aws_security_group.ecs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [aws_security_group.rds](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [aws_vpc_security_group_egress_rule.alb_to_ecs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_egress_rule) | resource |
| [aws_vpc_security_group_egress_rule.ecs_dns_tcp](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_egress_rule) | resource |
| [aws_vpc_security_group_egress_rule.ecs_dns_udp](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_egress_rule) | resource |
| [aws_vpc_security_group_egress_rule.ecs_https](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_egress_rule) | resource |
| [aws_vpc_security_group_egress_rule.ecs_to_rds](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_egress_rule) | resource |
| [aws_vpc_security_group_ingress_rule.alb_https](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_ingress_rule) | resource |
| [aws_vpc_security_group_ingress_rule.ecs_from_alb](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_ingress_rule) | resource |
| [aws_vpc_security_group_ingress_rule.rds_from_ecs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_ingress_rule) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name_prefix | Prefix applied to all resource names (e.g. saaf-dev). | `string` | n/a | yes |
| vpc_id | ID of the VPC where security groups are created. | `string` | n/a | yes |
| app_port | Port on which the application container listens. | `number` | `8080` | no |
| tags | Tags applied to all resources in this module. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| alb_security_group_id | ID of the Application Load Balancer security group. |
| ecs_security_group_id | ID of the ECS task security group. |
| rds_security_group_id | ID of the RDS security group. |

## Example Usage

```hcl
module "security_groups" {
  source = "../../modules/security_groups"

  name_prefix = "saaf-dev"
  vpc_id      = module.vpc.vpc_id
  app_port    = 8080

  tags = {
    Environment = "dev"
  }
}
```

See [examples/basic](examples/basic/) for a standalone runnable example.
<!-- END_TF_DOCS -->
