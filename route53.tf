data "aws_route53_zone" "app" {
  count        = var.route53_hosted_zone_id == "" && var.route53_hosted_zone_name != "" ? 1 : 0
  name         = var.route53_hosted_zone_name
  private_zone = false
}

locals {
  app_route53_zone_id = var.route53_hosted_zone_id != "" ? var.route53_hosted_zone_id : (
    length(data.aws_route53_zone.app) > 0 ? data.aws_route53_zone.app[0].zone_id : ""
  )
}

resource "aws_route53_record" "app_ipv4" {
  count   = var.app_hostname != "" && local.app_route53_zone_id != "" ? 1 : 0
  zone_id = local.app_route53_zone_id
  name    = var.app_hostname
  type    = "A"

  alias {
    name                   = aws_lb.main.dns_name
    zone_id                = aws_lb.main.zone_id
    evaluate_target_health = true
  }
}

