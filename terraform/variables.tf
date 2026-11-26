variable "aws_profile" {
  type     = string
  default  = null
  nullable = true
}

variable "aws_region" {
  type    = string
  default = "ap-southeast-1"
}

variable "common_tags" {
  type    = map(string)
  default = {}
}

variable "ecr_repositories" {
  type = map(object({
    repository_name = string
    retention_count = number
  }))
}

variable "github_oidc_roles" {
  description = "Map of GitHub Actions roles that can push to ECR"
  type = map(object({
    ecr_repo      = list(string)
    oidc_subjects = list(string)
    tags          = optional(map(string), {})
  }))
}