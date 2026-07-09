locals {
  common_tags = merge(
    var.tags,
    {
      Module = "autoscaling"
    }
  )
}
