data "aws_iam_openid_connect_provider" "github" {
  count = var.github_repository != null && var.github_oidc_provider_arn == null ? 1 : 0
  url   = "https://token.actions.githubusercontent.com"
}

resource "aws_iam_role" "ecs_task_execution" {
  name_prefix        = "${var.name_prefix}-ecs-exec-"
  assume_role_policy = data.aws_iam_policy_document.ecs_task_execution_assume.json

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-ecs-task-execution"
  })
}

resource "aws_iam_role_policy" "ecs_task_execution" {
  count = length(var.secrets_manager_arns) > 0 || length(var.execution_kms_key_arns) > 0 || length(var.cloudwatch_log_group_arns) > 0 || var.ecr_repository_arn != null ? 1 : 0

  name_prefix = "${var.name_prefix}-ecs-exec-"
  role        = aws_iam_role.ecs_task_execution.id
  policy      = data.aws_iam_policy_document.ecs_task_execution.json
}

resource "aws_iam_role" "ecs_task" {
  name_prefix        = "${var.name_prefix}-ecs-task-"
  assume_role_policy = data.aws_iam_policy_document.ecs_task_assume.json

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-ecs-task"
  })
}

resource "aws_iam_role_policy" "ecs_task" {
  name_prefix = "${var.name_prefix}-ecs-task-"
  role        = aws_iam_role.ecs_task.id
  policy      = data.aws_iam_policy_document.ecs_task.json
}

resource "aws_iam_role" "github_actions" {
  count = var.github_repository != null ? 1 : 0

  name_prefix        = "${var.name_prefix}-gh-"
  assume_role_policy = data.aws_iam_policy_document.github_actions_assume[0].json

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-github-actions"
  })
}

resource "aws_iam_role_policy" "github_actions" {
  count = var.github_repository != null ? 1 : 0

  name_prefix = "${var.name_prefix}-gh-"
  role        = aws_iam_role.github_actions[0].id
  policy      = data.aws_iam_policy_document.github_actions[0].json
}
