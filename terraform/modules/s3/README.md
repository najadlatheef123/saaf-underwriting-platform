# S3 Module

Creates an encrypted S3 bucket for borrower document storage.

## Purpose

Provides durable object storage for loan documents with:

- KMS server-side encryption (SSE-KMS)
- Versioning
- Public access block
- Deny-insecure-transport bucket policy
- Lifecycle transition to STANDARD_IA and noncurrent version expiration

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
| [aws_s3_bucket.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_lifecycle_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_lifecycle_configuration) | resource |
| [aws_s3_bucket_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_policy) | resource |
| [aws_s3_bucket_public_access_block.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block) | resource |
| [aws_s3_bucket_server_side_encryption_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_server_side_encryption_configuration) | resource |
| [aws_s3_bucket_versioning.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_versioning) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| bucket_name | Globally unique S3 bucket name. | `string` | n/a | yes |
| kms_key_arn | KMS key ARN for server-side encryption. | `string` | n/a | yes |
| name_prefix | Prefix applied to all resource names (e.g. saaf-dev). | `string` | n/a | yes |
| alb_access_logs_prefix | S3 prefix used for ALB access log delivery. | `string` | `"alb-access-logs"` | no |
| enable_alb_access_logs | Allow ELB service account to write ALB access logs to this bucket. | `bool` | `false` | no |
| enable_versioning | Enable bucket versioning. | `bool` | `true` | no |
| lifecycle_expiration_days | Days before noncurrent versions expire. Set to 0 to disable. | `number` | `365` | no |
| lifecycle_transition_days | Days before objects transition to infrequent access storage. | `number` | `90` | no |
| prevent_destroy | Prevent accidental bucket destruction. | `bool` | `false` | no |
| tags | Tags applied to all resources in this module. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| bucket_arn | ARN of the S3 bucket. |
| bucket_domain_name | Regional domain name of the bucket. |
| bucket_id | Name (ID) of the S3 bucket. |
| bucket_regional_domain_name | Regional domain name including region suffix. |

## Example Usage

```hcl
module "s3" {
  source = "../../modules/s3"

  name_prefix = "saaf-dev"
  bucket_name = "saaf-dev-documents-123456789012"
  kms_key_arn = module.kms.s3_key_arn

  tags = {
    Environment = "dev"
  }
}
```

See [examples/basic](examples/basic/) for a standalone runnable example.
<!-- END_TF_DOCS -->
