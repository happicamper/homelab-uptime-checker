module "alb_security_group" {
  for_each = var.alb_security_groups

  source  = "terraform-aws-modules/security-group/aws"
  version = "6.0.0"

  name        = each.value.name
  description = each.value.description
  vpc_id      = module.vpc["ecs-vpc"].vpc_id

  ingress_rules = each.value.ingress_rules
  egress_rules  = each.value.egress_rules

  tags = var.common_tags
}


module "ecs_security_group" {
  for_each = var.ecs_security_groups

  source  = "terraform-aws-modules/security-group/aws"
  version = "6.0.0"

  name        = each.value.name
  description = each.value.description
  vpc_id      = module.vpc["ecs-vpc"].vpc_id

  ingress_rules = {
    app = {
      from_port                    = 5000
      to_port                      = 5000
      ip_protocol                  = "tcp"
      referenced_security_group_id = module.alb_security_group["main"].id
      description                  = "Allow application traffic from ALB"
    }
  }

  egress_rules = each.value.egress_rules

  tags = var.common_tags
}