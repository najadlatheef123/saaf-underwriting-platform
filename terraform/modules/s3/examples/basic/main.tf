module "s3" {
  source = "../../"

  name_prefix = "saaf-example"
  bucket_name = "saaf-example-documents-123456789012"
  kms_key_arn = "arn:aws:kms:us-east-1:123456789012:key/00000000-0000-0000-0000-000000000002"

  enable_versioning = true

  tags = {
    Environment = "example"
  }
}
