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