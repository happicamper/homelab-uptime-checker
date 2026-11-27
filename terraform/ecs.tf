module "ecs" {
  for_each = var.ecs_clusters

  source  = "terraform-aws-modules/ecs/aws"
  version = "7.6.0" # v7.6.0

  cluster_name = each.value.name

  tags = var.common_tags
}

module "ecs_service" {
  for_each = var.ecs_services

  source  = "terraform-aws-modules/ecs/aws//modules/service"
  version = "7.6.0" # v7.6.0

  name        = each.value.name
  cluster_arn = module.ecs[each.value.cluster_key].cluster_arn

  cpu    = each.value.cpu
  memory = each.value.memory

  desired_count = each.value.desired_count

  ignore_task_definition_changes = false # set to true once everything running smoothly after initialization

  task_exec_iam_role_name = "homelab-uptime-checker-execution-role"
  tasks_iam_role_name     = "homelab-uptime-checker-task-role"

  enable_autoscaling       = true
  autoscaling_min_capacity = 1
  autoscaling_max_capacity = 1

  container_definitions = {
    redis = {
      image     = each.value.redis_image
      essential = true
      healthCheck = {
        command     = ["CMD-SHELL", "redis-cli ping | grep PONG"]
        interval    = 10
        timeout     = 5
        retries     = 3
        startPeriod = 5
      }
    }

    (each.value.name) = {
      image     = each.value.image
      essential = true
      environment = [
        { name = "REDIS_HOST", value = "127.0.0.1" },
        { name = "REDIS_PORT", value = "6379" },
        { name = "HOST_IP", value = "0.0.0.0" },
        { name = "HOST_PORT", value = "5000" }
      ]

      portMappings = [
        {
          name          = each.value.name
          containerPort = 5000
          hostPort      = 5000
          protocol      = "tcp"
        }
      ]

      dependsOn = [{
        containerName = "redis"
        condition     = "HEALTHY"
      }]
    }
  }

  subnet_ids = module.vpc["ecs-vpc"].private_subnets

  security_group_ids = [
    module.ecs_security_group["main"].id
  ]

  assign_public_ip = false

  load_balancer = {
    node = {
      target_group_arn = module.alb["main"].target_groups[each.value.target_group_key].arn
      container_name   = each.value.name
      container_port   = 5000
    }
  }

  tags = var.common_tags
}