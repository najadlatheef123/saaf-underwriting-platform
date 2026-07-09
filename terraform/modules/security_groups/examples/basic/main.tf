module "security_groups" {
  source = "../../"

  name_prefix = "saaf-example"
  vpc_id      = "vpc-0123456789abcdef0" # replace with a real VPC ID

  app_port = 8080

  tags = {
    Environment = "example"
  }
}
