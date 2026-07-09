output "secret_arns" {
  value = module.secrets_manager.secret_arns
}

output "secret_names" {
  value = module.secrets_manager.secret_names
}
