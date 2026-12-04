data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  service_arns = [
    for service_name in var.service_names :
    "arn:aws:ecs:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:service/${var.cluster_name}/${service_name}"
  ]

  task_definition_arns = [
    for family in var.task_definition_families :
    "arn:aws:ecs:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:task-definition/${family}:*"
  ]

  task_role_arns = [
    for role_name in var.task_role_names :
    "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${role_name}"
  ]
}

data "aws_iam_policy_document" "ecs_deploy" {
  statement {
    sid = "DescribeAndUpdateAllowedServices"

    actions = [
      "ecs:DescribeServices",
      "ecs:UpdateService",
    ]

    resources = local.service_arns
  }

  statement {
    sid = "ReadAndRegisterAllowedTaskDefinitions"

    actions = [
      "ecs:DescribeTaskDefinition",
      "ecs:RegisterTaskDefinition",
    ]

    resources = local.task_definition_arns
  }

  statement {
    sid       = "PassOnlyEcsTaskRoles"
    actions   = ["iam:PassRole"]
    resources = local.task_role_arns

    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_policy" "ecs_deploy" {
  name   = "${var.name}-policy"
  policy = data.aws_iam_policy_document.ecs_deploy.json
  tags   = var.common_tags
}

module "role" {
  source = "terraform-aws-modules/iam/aws//modules/iam-role"

  name = var.name

  enable_github_oidc     = true
  oidc_wildcard_subjects = var.oidc_subjects

  policies = {
    EcsDeploy = aws_iam_policy.ecs_deploy.arn
  }

  tags = var.common_tags
}