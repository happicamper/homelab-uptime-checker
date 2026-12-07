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

module "github_ecs_deploy_role" {
  for_each = var.github_ecs_deploy_roles

  source = "./modules/gh-ecs-deploy-role"

  name                     = each.value.name
  cluster_name             = each.value.cluster_name
  service_names            = each.value.service_names
  task_definition_families = each.value.task_definition_families

  task_role_arns = [
    module.ecs_service[each.value.ecs_service_key].task_exec_iam_role_arn,
    module.ecs_service[each.value.ecs_service_key].tasks_iam_role_arn,
  ]

  oidc_subjects = each.value.oidc_subjects

  common_tags = merge(
    var.common_tags,
    { Terraform = "true" },
    each.value.tags
  )
}