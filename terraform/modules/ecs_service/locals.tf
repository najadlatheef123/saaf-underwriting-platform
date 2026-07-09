locals {
  common_tags = merge(
    var.tags,
    {
      Module = "ecs_service"
    }
  )
}
