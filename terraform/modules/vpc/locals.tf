locals {
  az_count = length(var.availability_zones)

  # Map AZ name → index for stable subnet naming and CIDR lookup.
  az_indices = { for idx, az in var.availability_zones : az => idx }

  common_tags = merge(
    var.tags,
    {
      Module = "vpc"
    }
  )

  nat_gateway_count = var.enable_nat_gateway ? (var.single_nat_gateway ? 1 : local.az_count) : 0
}
