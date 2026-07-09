module "alb" {
  source = "../../"

  name_prefix = "saaf-example"
  vpc_id      = "vpc-0123456789abcdef0"

  subnet_ids = [
    "subnet-0123456789abcdef0",
    "subnet-0fedcba9876543210",
  ]

  security_group_ids = [
    "sg-0123456789abcdef0",
  ]

  certificate_arn = "arn:aws:acm:us-east-1:123456789012:certificate/00000000-0000-0000-0000-000000000001"

  enable_deletion_protection = false

  tags = {
    Environment = "example"
  }
}
