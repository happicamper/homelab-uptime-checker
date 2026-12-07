# ============================================================
# ECR Push role values
# ============================================================
route53_zone_name   = "garchives.click"
production_hostname = "prod.garchives.click"
staging_hostname    = "staging.garchives.click"

github_oidc_roles = {
  "homelab-uptimeChecker-github-ecrPush" = {
    ecr_repo      = ["homelab/uptime-checker"]
    oidc_subjects = ["repo:happicamper@18710305/homelab-uptime-checker@1462611511:ref:refs/heads/main"]
    tags = {
      environment = "homelab"
      project     = "homelab"
    }
  }
}

ecr_repositories = {
  uptime-checker = {
    repository_name = "homelab/uptime-checker"
    retention_count = 3
  }
}

# ============================================================
# ECS Deploy role values
# ============================================================
github_ecs_deploy_roles = {
  staging = {
    name                     = "uptimeChecker-gh-ecsDeploy-staging"
    cluster_name             = "homelab-uptime-checker"
    service_names            = ["homelab-uptime-checker-service-staging"]
    task_definition_families = ["homelab-uptime-checker-service-staging"]
    oidc_subjects            = ["repo:happicamper@18710305/homelab-uptime-checker@1462611511:environment:staging"]
    ecs_service_key          = "staging"
    tags                     = { Environment = "staging" }
  }

  production = {
    name                     = "uptimeChecker-gh-ecsDeploy-production"
    cluster_name             = "homelab-uptime-checker"
    service_names            = ["homelab-uptime-checker-service-prod"]
    task_definition_families = ["homelab-uptime-checker-service-prod"]
    oidc_subjects            = ["repo:happicamper@18710305/homelab-uptime-checker@1462611511:environment:production"]
    ecs_service_key          = "prod"
    tags                     = { Environment = "production" }
  }
}

# ============================================================
# ECS + Fargate values 
# ============================================================
ecs_clusters = {
  uptime-checker-cluster = {
    name = "homelab-uptime-checker"
  }
}

vpc = {
  ecs-vpc = {
    name = "homelab-uptime-checker"
    cidr = "10.0.0.0/16"

    azs = ["ap-southeast-1a", "ap-southeast-1b"]

    private_subnets = ["10.0.3.0/24", "10.0.4.0/24"]
    public_subnets  = ["10.0.30.0/24", "10.0.40.0/24"]

    enable_nat_gateway = true
    single_nat_gateway = true

    private_subnet_tags = { subnet = "private" }
    public_subnet_tags  = { subnet = "public" }

    tags = {
      environment = "homelab"
      managedby   = "terraform"
    }
  }
}

alb_security_groups = {
  main = {
    name        = "homelab-alb-sg"
    description = "Security group for the application load balancer"

    ingress_rules = {
      http = {
        from_port   = 80
        to_port     = 80
        ip_protocol = "tcp"
        cidr_ipv4   = "0.0.0.0/0"
        description = "Allow HTTP for HTTPS redirect"
      }
      https = {
        from_port   = 443
        to_port     = 443
        ip_protocol = "tcp"
        cidr_ipv4   = "0.0.0.0/0"
        description = "Allow HTTPS from the Internet"
      }
      staging = {
        from_port   = 8080
        to_port     = 8080
        ip_protocol = "tcp"
        cidr_ipv4   = "0.0.0.0/0"
        description = "Allow HTTP to staging listener"
      }
    }

    egress_rules = {
      all = {
        ip_protocol = "-1"
        cidr_ipv4   = "0.0.0.0/0"
        description = "Allow outbound traffic"
      }
    }
  }
}

ecs_security_groups = {
  main = {
    name        = "homelab-ecs-sg"
    description = "Security group for ECS tasks"

    egress_rules = {
      all = {
        ip_protocol = "-1"
        cidr_ipv4   = "0.0.0.0/0"
        description = "Allow outbound traffic"
      }
    }
  }
}

albs = {
  main = {
    name = "homelab-alb"
    app  = "uptime-checker"
    listeners = {
      prod = {
        port     = 80
        protocol = "HTTP"
        redirect = {
          port        = "443"
          protocol    = "HTTPS"
          status_code = "HTTP_301"
        }
      }
      staging = {
        port     = 8080
        protocol = "HTTP"
        forward  = { target_group_key = "uptime-checker-staging" }
      }
    }

    target_groups = {
      uptime-checker-prod = {
        name_prefix       = "prod-"
        protocol          = "HTTP"
        port              = 5000
        target_type       = "ip"
        create_attachment = false
        health_check      = { path = "/healthz", matcher = "200" }
      }
      uptime-checker-staging = {
        name_prefix       = "stg-"
        protocol          = "HTTP"
        port              = 5000
        target_type       = "ip"
        create_attachment = false
        health_check      = { path = "/healthz", matcher = "200" }
      }
    }
  }
}

ecs_services = {
  prod = {
    name        = "homelab-uptime-checker-service-prod"
    cluster_key = "uptime-checker-cluster"
    # Initial image only. CI owns this after first apply
    # (ignore_task_definition_changes = true).
    image             = "461194020292.dkr.ecr.ap-southeast-1.amazonaws.com/homelab/uptime-checker:8e464404b5ec0bb5b6cd4b80f212d1febf079f69"
    redis_image       = "redis:7.4-alpine"
    cpu               = 256
    memory            = 512
    desired_count     = 1
    target_group_key  = "uptime-checker-prod"
    capacity_provider = "FARGATE"
    subnet_type       = "private"

    environment = [
      { name = "APP_ENV", value = "production" },
      { name = "REDIS_HOST", value = "127.0.0.1" },
      { name = "REDIS_PORT", value = "6379" },
      { name = "HOST_IP", value = "0.0.0.0" },
      { name = "HOST_PORT", value = "5000" }
    ]

    tags = { Environment = "production" }
  }

  staging = {
    name              = "homelab-uptime-checker-service-staging"
    cluster_key       = "uptime-checker-cluster"
    image             = "461194020292.dkr.ecr.ap-southeast-1.amazonaws.com/homelab/uptime-checker:8e464404b5ec0bb5b6cd4b80f212d1febf079f69"
    redis_image       = "redis:7.4-alpine"
    cpu               = 256
    memory            = 512
    desired_count     = 1
    target_group_key  = "uptime-checker-staging"
    capacity_provider = "FARGATE_SPOT"
    subnet_type       = "private"

    environment = [
      { name = "APP_ENV", value = "staging" },
      { name = "REDIS_HOST", value = "127.0.0.1" },
      { name = "REDIS_PORT", value = "6379" },
      { name = "HOST_IP", value = "0.0.0.0" },
      { name = "HOST_PORT", value = "5000" }
    ]

    tags = { Environment = "staging" }
  }
}