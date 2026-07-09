resource "aws_cloudwatch_log_group" "this" {
  for_each = var.log_groups

  name              = "/${var.name_prefix}/${each.key}"
  retention_in_days = each.value.retention_in_days
  kms_key_id        = try(each.value.kms_key_arn, null)

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-${each.key}-logs"
    Tier = each.key
  })
}

resource "aws_sns_topic" "alarms" {
  count = var.create_sns_topic ? 1 : 0

  name              = "${var.name_prefix}-alarms"
  kms_master_key_id = var.sns_kms_key_arn

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-alarms"
  })
}

resource "aws_cloudwatch_metric_alarm" "this" {
  for_each = local.merged_alarms

  alarm_name          = "${var.name_prefix}-${each.key}"
  alarm_description   = each.value.description
  comparison_operator = each.value.comparison_operator
  evaluation_periods  = each.value.evaluation_periods
  metric_name         = each.value.metric_name
  namespace           = each.value.namespace
  period              = each.value.period
  statistic           = each.value.statistic
  threshold           = each.value.threshold
  treat_missing_data  = each.value.treat_missing_data
  alarm_actions       = local.alarm_actions
  dimensions          = try(each.value.dimensions, {})

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-${each.key}"
  })
}
