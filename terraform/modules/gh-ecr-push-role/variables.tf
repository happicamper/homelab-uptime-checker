variable "name" {
  description = "IAM role name"
  type        = string
}

variable "ecr_repo" {
  description = "ECR repositories that can push to"
  type        = list(string)
}

variable "oidc_subjects" {
  description = "GitHub OIDC subjects that will assume the role(e.g branches)"
  type        = list(string)
}

variable "common_tags" {
  type    = map(string)
  default = {}
}