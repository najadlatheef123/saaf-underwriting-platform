# ALB Module

Creates an internet-facing Application Load Balancer with HTTPS termination and target group health checks.

## Purpose

Provides the public entry point for the underwriting agent:

- Application Load Balancer in public subnets
- HTTPS listener (TLS 1.3 policy) using an ACM certificate supplied by the caller
- HTTP → HTTPS redirect on port 80
- Target group with `/readyz` readiness health checks
- Invalid header dropping enabled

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
| [aws_lb.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb) | resource |
| [aws_lb_listener.http_redirect](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener) | resource |
| [aws_lb_listener.https](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener) | resource |
| [aws_lb_target_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_target_group) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| certificate_arn | ACM certificate ARN for the HTTPS listener. | `string` | n/a | yes |
| name_prefix | Prefix applied to all resource names (e.g. saaf-dev). | `string` | n/a | yes |
| security_group_ids | Security group IDs attached to the ALB. | `list(string)` | n/a | yes |
| subnet_ids | Public subnet IDs for ALB placement. | `list(string)` | n/a | yes |
| vpc_id | ID of the VPC where the ALB is deployed. | `string` | n/a | yes |
| access_logs_bucket | S3 bucket for ALB access logs. | `string` | `null` | no |
| access_logs_prefix | S3 prefix for ALB access logs. | `string` | `"alb-access-logs"` | no |
| enable_access_logs | Enable ALB access logs to S3. | `bool` | `false` | no |
| enable_deletion_protection | Enable deletion protection on the load balancer. | `bool` | `true` | no |
| health_check_healthy_threshold | Consecutive successes before marking healthy. | `number` | `2` | no |
| health_check_interval | Health check interval in seconds. | `number` | `30` | no |
| health_check_path | HTTP path used for target group health checks. | `string` | `"/readyz"` | no |
| health_check_unhealthy_threshold | Consecutive failures before marking unhealthy. | `number` | `3` | no |
| idle_timeout | Idle timeout in seconds for the load balancer. | `number` | `60` | no |
| ssl_policy | TLS policy for the HTTPS listener. | `string` | `"ELBSecurityPolicy-TLS13-1-2-2021-06"` | no |
| target_port | Port on which the target group forwards traffic. | `number` | `8080` | no |
| tags | Tags applied to all resources in this module. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| https_listener_arn | ARN of the HTTPS listener. |
| load_balancer_arn | ARN of the Application Load Balancer. |
| load_balancer_arn_suffix | ARN suffix of the ALB for CloudWatch metric dimensions. |
| load_balancer_dns_name | DNS name of the Application Load Balancer. |
| load_balancer_zone_id | Route53 zone ID of the Application Load Balancer. |
| target_group_arn | ARN of the default target group. |

## Example Usage

```hcl
module "alb" {
  source = "../../modules/alb"

  name_prefix        = "saaf-dev"
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.vpc.public_subnet_ids
  security_group_ids = [module.security_groups.alb_security_group_id]
  certificate_arn    = var.acm_certificate_arn

  tags = {
    Environment = "dev"
  }
}
```

See [examples/basic](examples/basic/) for a standalone runnable example.
<!-- END_TF_DOCS -->
