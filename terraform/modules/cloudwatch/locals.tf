locals {
  common_tags = merge(
    var.tags,
    {
      Module = "cloudwatch"
    }
  )

  alarm_actions = concat(
    var.alarm_actions,
    var.create_sns_topic ? [aws_sns_topic.alarms[0].arn] : [],
  )

  default_alarms = var.enable_default_alarms && var.ecs_cluster_name != null && var.ecs_service_name != null ? {
    ecs-cpu-high = {
      description         = "ECS service average CPU above threshold"
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 3
      metric_name         = "CPUUtilization"
      namespace           = "AWS/ECS"
      period              = 300
      statistic           = "Average"
      threshold           = 80
      treat_missing_data  = "notBreaching"
      dimensions = {
        ClusterName = var.ecs_cluster_name
        ServiceName = var.ecs_service_name
      }
    }
  } : {}

  alb_alarms = var.enable_default_alarms && var.alb_arn_suffix != null ? {
    alb-5xx = {
      description         = "ALB target 5xx error count"
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 2
      metric_name         = "HTTPCode_Target_5XX_Count"
      namespace           = "AWS/ApplicationELB"
      period              = 300
      statistic           = "Sum"
      threshold           = 10
      treat_missing_data  = "notBreaching"
      dimensions = {
        LoadBalancer = var.alb_arn_suffix
      }
    }
  } : {}

  merged_alarms = merge(var.alarms, local.default_alarms, local.alb_alarms)
}
