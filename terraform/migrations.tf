#moved {
#  from = module.alb["main"].aws_lb_target_group.this["$(each.value.app)-prod"]
#  to   = module.alb["main"].aws_lb_target_group.this["uptime-checker-prod"]
#}

#moved {
#  from = module.alb["main"].aws_lb_target_group.this["$(each.value.app)-staging"]
#  to   = module.alb["main"].aws_lb_target_group.this["uptime-checker-staging"]
#}

#moved {
#  from = module.alb["main"].aws_lb_listener.this["stage"]
#  to   = module.alb["main"].aws_lb_listener.this["staging"]
#}
