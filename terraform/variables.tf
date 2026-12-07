# ============================================================
# Common variables
# ============================================================
variable "aws_profile" {
  type     = string
  default  = null
  nullable = true
}

variable "aws_region" {
  type    = string
  default = "ap-southeast-1"
}

variable "route53_zone_name" {
  description = "Existing public Route 53 hosted zone name"
  type        = string
}

variable "production_hostname" {
  description = "Production application hostname"
  type        = string
}

variable "staging_hostname" {
  description = "Staging application hostname"
  type        = string
}

variable "common_tags" {
  type    = map(string)
  default = {}
}

# ============================================================
# ECR variables
# ============================================================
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

# ============================================================
# ECS variables
# ============================================================
variable "ecs_clusters" {
  type = map(object({
    name = string
  }))
}

variable "vpc" {
  type = map(object({
    name                = string
    cidr                = string
    azs                 = list(string)
    single_nat_gateway  = string
    enable_nat_gateway  = bool
    private_subnets     = list(string)
    public_subnets      = list(string)
    private_subnet_tags = map(string)
    public_subnet_tags  = map(string)

  }))
}

variable "alb_security_groups" {
  type = map(object({
    name          = string
    description   = string
    ingress_rules = optional(any, {})
    egress_rules  = optional(any, {})
  }))
}

variable "ecs_security_groups" {
  type = map(object({
    name          = string
    description   = string
    ingress_rules = optional(any, {})
    egress_rules  = optional(any, {})
  }))
}

variable "albs" {
  description = "Application Load Balancers"

  type = map(object({
    name          = string
    app           = string
    listeners     = any
    target_groups = any
  }))
}

variable "ecs_services" {
  description = "ECS services to create"

  type = map(object({
    name             = string
    cluster_key      = string
    image            = string
    redis_image      = string
    cpu              = number
    memory           = number
    desired_count    = number
    target_group_key = string
  }))
}

# ============================================================
# ECS Deploy Role variables
# ============================================================

variable "github_ecs_deploy_roles" {
  description = "ECS Deploy role variables"
  type = map(object({
    name                     = string
    cluster_name             = string
    service_names            = list(string)
    task_definition_families = list(string)
    oidc_subjects            = list(string)
    ecs_service_key          = string
    tags                     = optional(map(string), {})
  }))
}