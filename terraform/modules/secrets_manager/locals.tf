locals {
  common_tags = merge(
    var.tags,
    {
      Module = "secrets_manager"
    }
  )
}
