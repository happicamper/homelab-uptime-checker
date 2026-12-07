locals {
  alb_listeners = {
    for key, alb in var.albs : key => merge(alb.listeners, {
      https = {
        port            = 443
        protocol        = "HTTPS"
        ssl_policy      = "ELBSecurityPolicy-TLS13-1-2-Res-2021-06"
        certificate_arn = aws_acm_certificate_validation.uptime_checker.certificate_arn
        fixed_response = {
          content_type = "text/plain"
          message_body = "Unknown host"
          status_code  = "404"
        }
        rules = {
          production = {
            priority = 100
            actions = [{
              forward = {
                target_group_key = "${alb.app}-prod"
              }
            }]
            conditions = [{
              host_header = {
                values = [var.production_hostname]
              }
            }]
          }
          staging = {
            priority = 110
            actions = [{
              forward = {
                target_group_key = "${alb.app}-staging"
              }
            }]
            conditions = [{
              host_header = {
                values = [var.staging_hostname]
              }
            }]
          }
        }
      }
    })
  }
}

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

  listeners     = local.alb_listeners[each.key]
  target_groups = each.value.target_groups

  tags = var.common_tags
}