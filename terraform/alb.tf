module "alb" {
  for_each = var.albs

  source  = "terraform-aws-modules/alb/aws"
  version = "10.5.1"

  name = each.value.name

  load_balancer_type = "application"
  internal           = false

  vpc_id  = module.vpc["ecs-vpc"].vpc_id
  subnets = module.vpc["ecs-vpc"].public_subnets

  security_groups = [
    module.alb_security_group["main"].id
  ]

  enable_deletion_protection = false

  listeners     = each.value.listeners
  target_groups = each.value.target_groups

  tags = var.common_tags
}