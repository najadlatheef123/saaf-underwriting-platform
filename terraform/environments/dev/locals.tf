locals {
  default_tags = merge(
    {
      Application = var.application
      Environment = var.environment
      Owner       = var.owner
      ManagedBy   = "terraform"
      Repository  = var.repository
      CostCenter  = var.cost_center
    },
    var.additional_tags
  )
}
