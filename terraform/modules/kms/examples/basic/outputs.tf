output "key_arns" {
  value = module.kms.key_arns
}

output "rds_key_arn" {
  value = module.kms.rds_key_arn
}

output "s3_key_arn" {
  value = module.kms.s3_key_arn
}

output "secrets_key_arn" {
  value = module.kms.secrets_key_arn
}
