# Secrets Manager Module

Creates KMS-encrypted secrets for application credentials.

## Purpose

Stores sensitive runtime configuration outside the container image:

- `database_url` — PostgreSQL connection string (populated by the RDS module)
- `anthropic_api_key` — LLM API key (placeholder; replace after apply)

Secrets are injected into ECS tasks at runtime by the ECS service module.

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
| [aws_secretsmanager_secret.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret) | resource |
| [aws_secretsmanager_secret_version.anthropic_api_key](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| kms_key_arn | KMS key ARN for secret encryption. | `string` | n/a | yes |
| name_prefix | Prefix applied to all resource names (e.g. saaf-dev). | `string` | n/a | yes |
| anthropic_api_key_placeholder | Initial placeholder value for the Anthropic API key secret. Replace manually or via CI after apply. | `string` | `"REPLACE_ME"` | no |
| create_anthropic_key_placeholder | Create an initial Anthropic API key secret version (must be replaced manually after apply). | `bool` | `false` | no |
| secrets | Map of secret logical names to recovery window and description metadata. | `map(object({ description = string, recovery_window_in_days = optional(number, 30) }))` | see variables.tf | no |
| tags | Tags applied to all resources in this module. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| secret_arns | Map of logical secret name to Secrets Manager ARN. |
| secret_ids | Map of logical secret name to Secrets Manager secret ID. |
| secret_names | Map of logical secret name to full secret name in Secrets Manager. |

## Example Usage

```hcl
module "secrets_manager" {
  source = "../../modules/secrets_manager"

  name_prefix = "saaf-dev"
  kms_key_arn = module.kms.secrets_key_arn

  tags = {
    Environment = "dev"
  }
}
```

See [examples/basic](examples/basic/) for a standalone runnable example.
<!-- END_TF_DOCS -->
