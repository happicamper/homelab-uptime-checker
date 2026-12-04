
variable "name" {
  type = string
}

variable "cluster_name" {
  type = string
}

variable "service_names" {
  type = list(string)
}

variable "task_definition_families" {
  type = list(string)
}

variable "task_role_names" {
  type = list(string)
}

variable "oidc_subjects" {
  type = list(string)
}

variable "common_tags" {
  type    = map(string)
  default = {}
}