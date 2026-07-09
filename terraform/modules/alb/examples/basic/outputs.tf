output "load_balancer_dns_name" {
  value = module.alb.load_balancer_dns_name
}

output "target_group_arn" {
  value = module.alb.target_group_arn
}

output "https_listener_arn" {
  value = module.alb.https_listener_arn
}
