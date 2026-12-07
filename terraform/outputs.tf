output "vpc_id" {
  description = "IDs of the VPCs"
  value = {
    for key, vpc in module.vpc : key => vpc.vpc_id
  }
}

output "public_subnets" {
  description = "Public subnet IDs by VPC"
  value = {
    for key, vpc in module.vpc : key => vpc.public_subnets
  }
}

output "private_subnets" {
  description = "Private subnet IDs by VPC"
  value = {
    for key, vpc in module.vpc : key => vpc.private_subnets
  }
}

output "application_urls" {
  description = "HTTPS URLs for the uptime checker environments"
  value = {
    production = "https://${var.production_hostname}"
    staging    = "https://${var.staging_hostname}"
  }
}

output "public_hosted_zone_name_servers" {
  description = "Delegate these nameservers at the domain registrar"
  value       = aws_route53_zone.public.name_servers
}