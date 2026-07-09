# VPC Module

Creates a multi-AZ VPC with tiered subnets, internet gateway, NAT gateways, and route tables for the Saaf underwriting platform.

## Architecture

```
                    Internet
                        │
                 Internet Gateway
                        │
        ┌───────────────┴───────────────┐
        │         Public Subnets        │  (ALB, NAT Gateway)
        │         AZ-a    │    AZ-b     │
        └─────────┬───────┴──────┬──────┘
                  │              │
           NAT Gateway    NAT Gateway (optional — single NAT for dev)
                  │              │
        ┌─────────┴──────────────┴──────┐
        │    Private App Subnets      │  (ECS Fargate)
        │         AZ-a    │    AZ-b     │
        └─────────────────────────────┘

        ┌─────────────────────────────┐
        │    Private DB Subnets       │  (RDS — no internet route)
        │         AZ-a    │    AZ-b     │
        └─────────────────────────────┘
```

## Features

- **2+ Availability Zones** — minimum two AZs enforced by variable validation
- **Three subnet tiers** — public, private application, private database
- **Configurable CIDR** — VPC and per-subnet CIDR blocks supplied by caller
- **Internet Gateway** — attached to the VPC for public subnet ingress/egress
- **Configurable NAT** — single NAT (dev/staging) or one per AZ (prod)
- **Isolated database tier** — private DB subnets have no default route to the internet
- **Standard tagging** — `Name`, `Tier`, and caller-supplied tags on all resources

## NAT Gateway modes

| Mode | Variable | NAT count | Use case |
|------|----------|-----------|----------|
| Single NAT | `single_nat_gateway = true` | 1 | Dev, staging — lower cost |
| Per-AZ NAT | `single_nat_gateway = false` | 1 per AZ | Prod — AZ-local egress, no cross-AZ NAT dependency |

When `enable_nat_gateway = false`, private application subnets are created without a default internet route.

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
| [aws_eip.nat](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eip) | resource |
| [aws_internet_gateway.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/internet_gateway) | resource |
| [aws_nat_gateway.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/nat_gateway) | resource |
| [aws_route.private_app_nat](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route.public_internet](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route_table.private_app](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table) | resource |
| [aws_route_table.private_db](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table) | resource |
| [aws_route_table.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table) | resource |
| [aws_route_table_association.private_app](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association) | resource |
| [aws_route_table_association.private_db](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association) | resource |
| [aws_route_table_association.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association) | resource |
| [aws_subnet.private_app](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet) | resource |
| [aws_subnet.private_db](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet) | resource |
| [aws_subnet.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet) | resource |
| [aws_vpc.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| availability_zones | List of availability zones for subnet placement (minimum 2). | `list(string)` | n/a | yes |
| name_prefix | Prefix applied to all resource names (e.g. saaf-dev). | `string` | n/a | yes |
| private_app_subnet_cidrs | CIDR blocks for private application subnets (one per AZ). | `list(string)` | n/a | yes |
| private_db_subnet_cidrs | CIDR blocks for private database subnets (one per AZ). | `list(string)` | n/a | yes |
| public_subnet_cidrs | CIDR blocks for public subnets (one per AZ). | `list(string)` | n/a | yes |
| vpc_cidr | CIDR block for the VPC. | `string` | n/a | yes |
| enable_nat_gateway | Whether to provision NAT gateways for private application subnet egress. | `bool` | `true` | no |
| single_nat_gateway | Use a single NAT gateway instead of one per AZ (cost optimization for non-prod). | `bool` | `false` | no |
| tags | Tags applied to all resources in this module. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| availability_zones | Availability zones used by this VPC. |
| internet_gateway_id | ID of the internet gateway. |
| nat_gateway_ids | IDs of NAT gateways. |
| nat_gateway_public_ips | Public IP addresses of NAT gateways. |
| private_app_route_table_ids | IDs of private application route tables. Single ID when single_nat_gateway is true; one per AZ otherwise. |
| private_app_subnet_arns | ARNs of private application subnets, keyed by availability zone. |
| private_app_subnet_ids | IDs of private application subnets, ordered by availability zone. |
| private_db_route_table_id | ID of the private database route table. |
| private_db_subnet_arns | ARNs of private database subnets, keyed by availability zone. |
| private_db_subnet_ids | IDs of private database subnets, ordered by availability zone. |
| public_route_table_id | ID of the public route table. |
| public_subnet_arns | ARNs of public subnets, keyed by availability zone. |
| public_subnet_ids | IDs of public subnets, ordered by availability zone. |
| route_table_ids | All route table IDs created by this module. |
| vpc_arn | ARN of the VPC. |
| vpc_cidr_block | CIDR block of the VPC. |
| vpc_id | ID of the VPC. |

## Example Usage

```hcl
module "vpc" {
  source = "../../modules/vpc"

  name_prefix        = "saaf-dev"
  vpc_cidr           = "10.0.0.0/16"
  availability_zones = ["us-east-1a", "us-east-1b"]

  public_subnet_cidrs      = ["10.0.0.0/24", "10.0.1.0/24"]
  private_app_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
  private_db_subnet_cidrs  = ["10.0.20.0/24", "10.0.21.0/24"]

  enable_nat_gateway = true
  single_nat_gateway = true

  tags = {
    Application = "saaf"
    Environment = "dev"
  }
}
```

See [examples/basic](examples/basic/) for a standalone runnable example.
<!-- END_TF_DOCS -->

## Design notes

- Public subnets set `map_public_ip_on_launch = true` for NAT gateway placement.
- DNS hostnames and DNS support are enabled on the VPC.
- Database subnets use a dedicated route table with **no** `0.0.0.0/0` route, keeping RDS fully isolated from the internet.
- EIP creation depends on the internet gateway to avoid timing issues during initial provisioning.
