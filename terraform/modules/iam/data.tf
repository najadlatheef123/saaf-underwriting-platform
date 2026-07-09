data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "ecs_task_execution_assume" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

data "aws_iam_policy_document" "ecs_task_assume" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

data "aws_iam_policy_document" "github_actions_assume" {
  count = var.github_repository != null ? 1 : 0

  statement {
    effect = "Allow"

    principals {
      type        = "Federated"
      identifiers = [local.github_oidc_provider_arn]
    }

    actions = ["sts:AssumeRoleWithWebIdentity"]

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        for branch in var.github_deploy_branches :
        "repo:${var.github_repository}:ref:refs/heads/${branch}"
      ]
    }
  }
}

data "aws_iam_policy_document" "ecs_task_execution" {
  dynamic "statement" {
    for_each = length(var.cloudwatch_log_group_arns) > 0 ? [1] : []
    content {
      sid    = "CloudWatchLogsWrite"
      effect = "Allow"
      actions = [
        "logs:CreateLogStream",
        "logs:PutLogEvents",
      ]
      resources = [for arn in var.cloudwatch_log_group_arns : "${arn}:*"]
    }
  }

  dynamic "statement" {
    for_each = length(var.secrets_manager_arns) > 0 ? [1] : []
    content {
      sid    = "SecretsManagerRead"
      effect = "Allow"
      actions = [
        "secretsmanager:GetSecretValue",
      ]
      resources = var.secrets_manager_arns
    }
  }

  dynamic "statement" {
    for_each = length(var.execution_kms_key_arns) > 0 ? [1] : []
    content {
      sid    = "KMSDecryptExecution"
      effect = "Allow"
      actions = [
        "kms:Decrypt",
        "kms:DescribeKey",
      ]
      resources = var.execution_kms_key_arns
    }
  }

  dynamic "statement" {
    for_each = var.ecr_repository_arn != null ? [1] : []
    content {
      sid       = "ECRAuth"
      effect    = "Allow"
      actions   = ["ecr:GetAuthorizationToken"]
      resources = ["*"]
    }
  }

  dynamic "statement" {
    for_each = var.ecr_repository_arn != null ? [1] : []
    content {
      sid    = "ECRRepositoryRead"
      effect = "Allow"
      actions = [
        "ecr:BatchCheckLayerAvailability",
        "ecr:GetDownloadUrlForLayer",
        "ecr:BatchGetImage",
      ]
      resources = [var.ecr_repository_arn]
    }
  }
}

data "aws_iam_policy_document" "ecs_task" {
  dynamic "statement" {
    for_each = var.s3_bucket_arn != null ? [1] : []
    content {
      sid    = "S3DocumentAccess"
      effect = "Allow"
      actions = [
        "s3:GetObject",
        "s3:PutObject",
        "s3:ListBucket",
      ]
      resources = [
        var.s3_bucket_arn,
        "${var.s3_bucket_arn}/*",
      ]
    }
  }

  dynamic "statement" {
    for_each = length(var.task_kms_key_arns) > 0 ? [1] : []
    content {
      sid    = "KMSForS3"
      effect = "Allow"
      actions = [
        "kms:Decrypt",
        "kms:GenerateDataKey",
        "kms:DescribeKey",
      ]
      resources = var.task_kms_key_arns
    }
  }

  dynamic "statement" {
    for_each = var.ses_identity_arn != null ? [1] : []
    content {
      sid    = "SESSendEmail"
      effect = "Allow"
      actions = [
        "ses:SendEmail",
        "ses:SendRawEmail",
      ]
      resources = [var.ses_identity_arn]
    }
  }
}

data "aws_iam_policy_document" "github_actions" {
  count = var.github_repository != null ? 1 : 0

  dynamic "statement" {
    for_each = var.ecs_cluster_arn != null && var.ecs_service_arn != null ? [1] : []
    content {
      sid    = "ECSDeployScoped"
      effect = "Allow"
      actions = [
        "ecs:DescribeServices",
        "ecs:DescribeTaskDefinition",
        "ecs:DescribeTasks",
        "ecs:ListTasks",
        "ecs:RegisterTaskDefinition",
        "ecs:UpdateService",
      ]
      resources = [
        var.ecs_cluster_arn,
        var.ecs_service_arn,
        "arn:aws:ecs:*:*:task-definition/${var.name_prefix}-underwriting-agent:*",
      ]
    }
  }

  dynamic "statement" {
    for_each = var.ecs_cluster_arn == null || var.ecs_service_arn == null ? [1] : []
    content {
      sid    = "ECSDeployBroad"
      effect = "Allow"
      actions = [
        "ecs:DescribeServices",
        "ecs:DescribeTaskDefinition",
        "ecs:DescribeTasks",
        "ecs:ListTasks",
        "ecs:RegisterTaskDefinition",
        "ecs:UpdateService",
      ]
      resources = ["*"]
    }
  }

  dynamic "statement" {
    for_each = var.ecr_repository_arn != null ? [1] : []
    content {
      sid       = "ECRAuth"
      effect    = "Allow"
      actions   = ["ecr:GetAuthorizationToken"]
      resources = ["*"]
    }
  }

  dynamic "statement" {
    for_each = var.ecr_repository_arn != null ? [1] : []
    content {
      sid    = "ECRPush"
      effect = "Allow"
      actions = [
        "ecr:BatchCheckLayerAvailability",
        "ecr:CompleteLayerUpload",
        "ecr:GetDownloadUrlForLayer",
        "ecr:InitiateLayerUpload",
        "ecr:PutImage",
        "ecr:UploadLayerPart",
        "ecr:BatchGetImage",
      ]
      resources = [var.ecr_repository_arn]
    }
  }

  statement {
    sid    = "PassRoles"
    effect = "Allow"
    actions = [
      "iam:PassRole",
    ]
    resources = [
      aws_iam_role.ecs_task_execution.arn,
      aws_iam_role.ecs_task.arn,
    ]
  }
}
