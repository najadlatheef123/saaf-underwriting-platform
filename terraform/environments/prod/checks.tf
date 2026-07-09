check "environment_name" {
  assert {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

check "ecs_capacity_bounds" {
  assert {
    condition     = var.ecs_min_capacity <= var.ecs_max_capacity
    error_message = "ecs_min_capacity must be less than or equal to ecs_max_capacity."
  }
}

check "ecs_desired_within_bounds" {
  assert {
    condition     = var.ecs_desired_count >= var.ecs_min_capacity && var.ecs_desired_count <= var.ecs_max_capacity
    error_message = "ecs_desired_count must fall between ecs_min_capacity and ecs_max_capacity."
  }
}

check "container_image_requires_ecr" {
  assert {
    condition     = var.container_image == "" || var.ecr_repository_arn != null
    error_message = "ecr_repository_arn is required when container_image is set."
  }
}

check "acm_certificate_format" {
  assert {
    condition     = can(regex("^arn:aws:acm:", var.acm_certificate_arn))
    error_message = "acm_certificate_arn must be a valid ACM certificate ARN."
  }
}

check "container_image_required" {
  assert {
    condition     = length(var.container_image) > 0
    error_message = "container_image is required in production."
  }
}

check "cost_center_required" {
  assert {
    condition     = length(var.cost_center) > 0
    error_message = "cost_center is required in production for cost allocation tagging."
  }
}
