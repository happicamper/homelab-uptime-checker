data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  ecr_repo_arns = [
    for repo in var.ecr_repo :
    "arn:aws:ecr:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:repository/${repo}"
  ]
}

data "aws_iam_policy_document" "ecr_push" {
  statement {
    sid       = "EcrAuth"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid = "EcrPushPull"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage",
    ]
    resources = local.ecr_repo_arns
  }
}

resource "aws_iam_policy" "ecr_push" {
  name   = "${var.name}-ecr-push"
  policy = data.aws_iam_policy_document.ecr_push.json
  tags   = var.common_tags
}

module "role" {
  source = "terraform-aws-modules/iam/aws//modules/iam-role"

  name = var.name

  enable_github_oidc     = true
  oidc_wildcard_subjects = var.oidc_subjects

  policies = {
    EcrPush = aws_iam_policy.ecr_push.arn
  }

  tags = var.common_tags
}