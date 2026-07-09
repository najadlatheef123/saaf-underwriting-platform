module "secrets_manager" {
  source = "../../"

  name_prefix = "saaf-example"
  kms_key_arn = "arn:aws:kms:us-east-1:123456789012:key/00000000-0000-0000-0000-000000000003"

  tags = {
    Environment = "example"
  }
}
