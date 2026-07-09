module "cloudwatch" {
  source = "../../"

  name_prefix = "saaf-example"

  log_groups = {
    ecs = {
      retention_in_days = 7
    }
  }

  enable_default_alarms = false

  tags = {
    Environment = "example"
  }
}
