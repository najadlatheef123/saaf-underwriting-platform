# KMS Module

Creates customer-managed KMS keys for encrypting RDS, S3, Secrets Manager, and optionally CloudWatch Logs.

## Purpose

Provides encryption at rest with key rotation enabled and service-scoped key policies following least privilege.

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
| [aws_kms_alias.cloudwatch](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_alias.rds](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_alias.s3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_alias.secrets](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_key.cloudwatch](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_kms_key.rds](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_kms_key.s3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_kms_key.secrets](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name_prefix | Prefix applied to all resource names (e.g. saaf-dev). | `string` | n/a | yes |
| additional_key_policy_statements | Additional IAM policy statements merged into each KMS key policy. | `list(any)` | `[]` | no |
| deletion_window_in_days | Waiting period before KMS key deletion (7–30 days). | `number` | `30` | no |
| enable_cloudwatch_key | Whether to create a dedicated KMS key for CloudWatch Logs encryption. | `bool` | `false` | no |
| tags | Tags applied to all resources in this module. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| cloudwatch_key_arn | ARN of the KMS key used for CloudWatch Logs encryption (null if disabled). |
| key_arns | Map of service name to KMS key ARN for downstream IAM policies. |
| rds_key_arn | ARN of the KMS key used for RDS encryption. |
| s3_key_arn | ARN of the KMS key used for S3 encryption. |
| secrets_key_arn | ARN of the KMS key used for Secrets Manager encryption. |

## Example Usage

```hcl
module "kms" {
  source = "../../modules/kms"

  name_prefix           = "saaf-dev"
  enable_cloudwatch_key = true

  tags = {
    Environment = "dev"
  }
}
```

See [examples/basic](examples/basic/) for a standalone runnable example.
<!-- END_TF_DOCS -->
