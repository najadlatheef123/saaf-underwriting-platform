# RDS Module

Creates an encrypted PostgreSQL 16 instance and writes the application connection string to Secrets Manager.

## Purpose

Provides the underwriting agent database with:

- Private subnet placement
- KMS encryption at rest
- Automated backups and optional Multi-AZ
- Performance Insights
- Storage autoscaling (gp3)
- `DATABASE_URL` secret in SQLAlchemy/psycopg format

Default database: `saaf` / user: `saaf` (aligned with application config).

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5.0 |
| aws | ~> 5.0 |
| random | ~> 3.6 |

## Providers

| Name | Version |
|------|---------|
| aws | ~> 5.0 |
| random | ~> 3.6 |

## Resources

| Name | Type |
|------|------|
| [aws_db_instance.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_instance) | resource |
| [aws_db_parameter_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_parameter_group) | resource |
| [aws_db_subnet_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_subnet_group) | resource |
| [aws_secretsmanager_secret_version.database_url](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |
| [random_password.master](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| kms_key_arn | KMS key ARN for storage encryption. | `string` | n/a | yes |
| name_prefix | Prefix applied to all resource names (e.g. saaf-dev). | `string` | n/a | yes |
| security_group_ids | Security group IDs attached to the RDS instance. | `list(string)` | n/a | yes |
| subnet_ids | Private database subnet IDs for the DB subnet group. | `list(string)` | n/a | yes |
| allocated_storage | Initial allocated storage in GiB. | `number` | `20` | no |
| auto_minor_version_upgrade | Enable automatic minor version upgrades. | `bool` | `true` | no |
| backup_retention_period | Number of days to retain automated backups. | `number` | `7` | no |
| backup_window | Preferred backup window in UTC. | `string` | `"03:00-04:00"` | no |
| database_name | Name of the default database. | `string` | `"saaf"` | no |
| database_url_secret_id | Secrets Manager secret ID where the DATABASE_URL connection string will be stored. | `string` | `null` | no |
| deletion_protection | Enable deletion protection. | `bool` | `true` | no |
| engine_version | PostgreSQL engine version. | `string` | `"16.4"` | no |
| instance_class | RDS instance class. | `string` | `"db.t4g.medium"` | no |
| maintenance_window | Preferred maintenance window in UTC. | `string` | `"sun:04:00-sun:05:00"` | no |
| master_username | Master username for the database. | `string` | `"saaf"` | no |
| max_allocated_storage | Maximum storage for autoscaling (GiB). Set to 0 to disable. | `number` | `100` | no |
| multi_az | Enable Multi-AZ deployment. | `bool` | `true` | no |
| performance_insights_enabled | Enable Performance Insights. | `bool` | `true` | no |
| performance_insights_retention_period | Performance Insights retention period in days. | `number` | `7` | no |
| prevent_destroy | Prevent accidental RDS instance destruction. | `bool` | `false` | no |
| skip_final_snapshot | Skip final snapshot on destroy (use false in production). | `bool` | `false` | no |
| tags | Tags applied to all resources in this module. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| database_url_secret_version_id | Version ID of the DATABASE_URL secret written by this module. |
| db_instance_arn | ARN of the RDS instance. |
| db_instance_endpoint | Connection endpoint (hostname) for the RDS instance. |
| db_instance_port | Port on which the database accepts connections. |
| db_name | Name of the default database. |
| db_subnet_group_name | Name of the DB subnet group. |

## Example Usage

```hcl
module "rds" {
  source = "../../modules/rds"

  name_prefix        = "saaf-dev"
  subnet_ids         = module.vpc.private_db_subnet_ids
  security_group_ids = [module.security_groups.rds_security_group_id]
  kms_key_arn        = module.kms.rds_key_arn

  database_url_secret_id = module.secrets_manager.secret_ids["database_url"]

  tags = {
    Environment = "dev"
  }
}
```

See [examples/basic](examples/basic/) for a standalone runnable example.
<!-- END_TF_DOCS -->
