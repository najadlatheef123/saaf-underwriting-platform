# IAM Module

Creates IAM roles for ECS task execution, ECS task runtime, and optional GitHub Actions deployment.

## Purpose

Implements least-privilege access:

**Task execution role**
- Pull container images from a pre-existing ECR repository (when configured)
- Read configured Secrets Manager secrets
- Decrypt configured KMS keys
- Write CloudWatch Logs (via managed policy)

**Task role**
- Read/write objects in the document S3 bucket
- Send email via SES from a verified sender address
- Decrypt KMS keys for S3

**GitHub Actions role** (optional)
- OIDC trust for a specified `org/repo`
- ECS deploy and ECR push permissions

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
| [aws_iam_role.ecs_task](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.ecs_task_execution](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.github_actions](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.ecs_task](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.ecs_task_execution](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.github_actions](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name_prefix | Prefix applied to all resource names (e.g. saaf-dev). | `string` | n/a | yes |
| cloudwatch_log_group_arns | CloudWatch log group ARNs the task execution role may write to. | `list(string)` | `[]` | no |
| ecr_repository_arn | ARN of the pre-existing ECR repository for task execution role image-pull permissions. | `string` | `null` | no |
| ecs_cluster_arn | ARN of the ECS cluster scoped for GitHub Actions deploy permissions. | `string` | `null` | no |
| ecs_service_arn | ARN of the ECS service scoped for GitHub Actions deploy permissions. | `string` | `null` | no |
| execution_kms_key_arns | KMS key ARNs the task execution role may decrypt (secrets, logs). | `list(string)` | `[]` | no |
| github_deploy_branches | Git branches permitted to assume the GitHub Actions deployment role. | `list(string)` | `["main"]` | no |
| github_oidc_provider_arn | ARN of the GitHub Actions OIDC provider. Auto-looked up when null and github_repository is set. | `string` | `null` | no |
| github_repository | GitHub repository in org/repo format allowed to assume the deployment role. | `string` | `null` | no |
| s3_bucket_arn | ARN of the S3 document bucket for task role permissions. | `string` | `null` | no |
| secrets_manager_arns | ARNs of Secrets Manager secrets accessible by the ECS task execution role. | `list(string)` | `[]` | no |
| ses_from_address | Verified SES sender address scoped in the ECS task role. | `string` | `"loans@saaffinance.com"` | no |
| ses_identity_arn | Optional SES identity ARN to scope SendEmail permissions. | `string` | `null` | no |
| task_kms_key_arns | KMS key ARNs the task role may use (typically S3 CMK only). | `list(string)` | `[]` | no |
| tags | Tags applied to all resources in this module. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| ecs_task_execution_role_arn | ARN of the ECS task execution role. |
| ecs_task_execution_role_name | Name of the ECS task execution role. |
| ecs_task_role_arn | ARN of the ECS task role. |
| ecs_task_role_name | Name of the ECS task role. |
| github_actions_role_arn | ARN of the GitHub Actions deployment role (OIDC). |

## Example Usage

```hcl
module "iam" {
  source = "../../modules/iam"

  name_prefix = "saaf-dev"

  ecr_repository_arn      = module.ecr.repository_arn
  s3_bucket_arn           = module.s3.bucket_arn
  secrets_manager_arns    = values(module.secrets_manager.secret_arns)
  execution_kms_key_arns  = [module.kms.secrets_key_arn]
  task_kms_key_arns       = [module.kms.s3_key_arn]
  cloudwatch_log_group_arns = [module.cloudwatch.log_group_arns["ecs"]]

  tags = {
    Environment = "dev"
  }
}
```

See [examples/basic](examples/basic/) for a standalone runnable example.
<!-- END_TF_DOCS -->
