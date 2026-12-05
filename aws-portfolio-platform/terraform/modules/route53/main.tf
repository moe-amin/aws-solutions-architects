resource "aws_route53_record" "certificate_validation" {
  for_each = var.domain_validation_options

  zone_id = var.zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.record]

  allow_overwrite = false
}