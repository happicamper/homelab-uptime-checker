resource "aws_route53_zone" "public" {
  name = var.route53_zone_name

  tags = var.common_tags
}

resource "aws_acm_certificate" "uptime_checker" {
  domain_name               = var.production_hostname
  subject_alternative_names = [var.staging_hostname]
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = var.common_tags
}

resource "aws_route53_record" "certificate_validation" {
  for_each = {
    for option in aws_acm_certificate.uptime_checker.domain_validation_options :
    option.domain_name => {
      name   = option.resource_record_name
      record = option.resource_record_value
      type   = option.resource_record_type
    }
  }

  zone_id         = aws_route53_zone.public.zone_id
  name            = each.value.name
  type            = each.value.type
  records         = [each.value.record]
  ttl             = 60
  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "uptime_checker" {
  certificate_arn = aws_acm_certificate.uptime_checker.arn

  validation_record_fqdns = [
    for record in aws_route53_record.certificate_validation : record.fqdn
  ]
}

resource "aws_route53_record" "uptime_checker" {
  for_each = {
    production = var.production_hostname
    staging    = var.staging_hostname
  }

  zone_id = aws_route53_zone.public.zone_id
  name    = each.value
  type    = "A"

  alias {
    name                   = module.alb["main"].dns_name
    zone_id                = module.alb["main"].zone_id
    evaluate_target_health = true
  }
}
