resource "aws_secretsmanager_secret" "this" {
  for_each = var.secrets

  name                    = "${var.name_prefix}/${each.key}"
  description             = each.value.description
  recovery_window_in_days = each.value.recovery_window_in_days
  kms_key_id              = var.kms_key_arn

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-${replace(each.key, "_", "-")}"
  })
}

resource "aws_secretsmanager_secret_version" "anthropic_api_key" {
  count = var.create_anthropic_key_placeholder && contains(keys(var.secrets), "anthropic_api_key") ? 1 : 0

  secret_id     = aws_secretsmanager_secret.this["anthropic_api_key"].id
  secret_string = var.anthropic_api_key_placeholder

  lifecycle {
    ignore_changes = [secret_string]
  }
}
