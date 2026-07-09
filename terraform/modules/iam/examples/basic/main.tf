module "iam" {
  source = "../../"

  name_prefix = "saaf-example"

  ecr_repository_arn = "arn:aws:ecr:us-east-1:123456789012:repository/saaf-underwriting-agent"
  s3_bucket_arn      = "arn:aws:s3:::saaf-example-documents"

  secrets_manager_arns = [
    "arn:aws:secretsmanager:us-east-1:123456789012:secret:saaf-example/database_url-AbCdEf",
  ]

  execution_kms_key_arns = [
    "arn:aws:kms:us-east-1:123456789012:key/00000000-0000-0000-0000-000000000001",
  ]

  task_kms_key_arns = [
    "arn:aws:kms:us-east-1:123456789012:key/00000000-0000-0000-0000-000000000002",
  ]

  cloudwatch_log_group_arns = [
    "arn:aws:logs:us-east-1:123456789012:log-group:/saaf-example/ecs:*",
  ]

  tags = {
    Environment = "example"
  }
}
