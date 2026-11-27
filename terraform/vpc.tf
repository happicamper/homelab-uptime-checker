module "vpc" {
  for_each = var.vpc

  source  = "terraform-aws-modules/vpc/aws"
  version = "6.9.0"

  name = each.value.name
  cidr = each.value.cidr

  azs = each.value.azs

  private_subnets = each.value.private_subnets

  public_subnets = each.value.public_subnets

  enable_nat_gateway = each.value.enable_nat_gateway
  single_nat_gateway = each.value.single_nat_gateway

  private_subnet_tags = each.value.private_subnet_tags

  public_subnet_tags = each.value.public_subnet_tags

  tags = var.common_tags
}