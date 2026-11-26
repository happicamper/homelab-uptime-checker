output "github_ecr_push_role_arns" {
  value = { for k, m in module.github_ecr_push_role : k => m.role_arns }
}