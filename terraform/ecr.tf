module "ecr" {
  for_each = var.ecr_repositories

  source  = "terraform-aws-modules/ecr/aws"
  version = "3.2.0"

  repository_name                 = each.value.repository_name
  repository_image_tag_mutability = "IMMUTABLE"

  repository_lifecycle_policy = jsonencode({
    rules = [
      {
        rulePriority = 1,
        description  = "Keep last ${each.value.retention_count} images",
        selection = {
          tagStatus      = "tagged",
          tagPatternList = ["v*-rc.*"],
          countType      = "imageCountMoreThan",
          countNumber    = each.value.retention_count
        },
        action = {
          type = "expire"
        }
      }
    ]
  })

  tags = var.common_tags
}