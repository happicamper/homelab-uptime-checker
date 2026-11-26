module "github_ecr_push_role" {
  source   = "./modules/gh-ecr-push-role"
  for_each = var.github_oidc_roles

  name          = each.key
  ecr_repo      = each.value.ecr_repo
  oidc_subjects = each.value.oidc_subjects

  common_tags = merge(
    var.common_tags,
    { Terraform = "true" },
    each.value.tags
  )
}