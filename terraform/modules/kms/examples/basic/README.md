# KMS Module — Basic Example

This example creates customer-managed KMS keys for RDS, S3, Secrets Manager, and CloudWatch Logs. From this directory, run `terraform init` and `terraform plan` to validate the configuration (AWS credentials required). Keys are created with rotation enabled and a 30-day deletion window.
