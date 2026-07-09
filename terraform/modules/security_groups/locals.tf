locals {
  common_tags = merge(
    var.tags,
    {
      Module = "security_groups"
    }
  )
}
