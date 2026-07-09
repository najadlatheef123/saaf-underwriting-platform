module "rds" {
  source = "../../"

  name_prefix = "saaf-example"

  subnet_ids = [
    "subnet-0123456789abcdef0",
    "subnet-0fedcba9876543210",
  ]

  security_group_ids = [
    "sg-0123456789abcdef0",
  ]

  kms_key_arn = "arn:aws:kms:us-east-1:123456789012:key/00000000-0000-0000-0000-000000000001"

  multi_az            = false
  deletion_protection = false
  skip_final_snapshot = true
  prevent_destroy     = false

  tags = {
    Environment = "example"
  }
}
