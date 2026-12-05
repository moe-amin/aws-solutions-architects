output "validation_record_fqdns" {
  description = "Fully qualified DNS names of the ACM validation records."
  value       = [for record in aws_route53_record.certificate_validation : record.fqdn]
}