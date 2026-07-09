module "kms" {
  source = "../../"

  name_prefix           = "saaf-example"
  enable_cloudwatch_key = true

  tags = {
    Environment = "example"
  }
}
