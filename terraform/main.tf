resource "random_id" "tunnel_secret" {
  byte_length = 32
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "k8s" {
  account_id = var.account_id
  name       = var.tunnel_name
  secret     = random_id.tunnel_secret.b64_std
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "k8s" {
  account_id = var.account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.k8s.id

  config {
    ingress_rule {
      hostname = "app.${var.domain}"
      service  = "http://istio-gateway.istio-ingress.svc.cluster.local:80"
    }

    ingress_rule {
      hostname = "grafana.ops.${var.domain}"
      service  = "http://monitoring-grafana.monitoring.svc.cluster.local:80"
    }

    ingress_rule {
      hostname = "metrics.ops.${var.domain}"
      service  = "http://vmsingle-monitoring.monitoring.svc.cluster.local:8428"
    }

    ingress_rule {
      service = "http_status:404"
    }
  }
}

locals {
  proxied_hosts = toset([
    "app",
    "grafana.ops",
    "metrics.ops",
  ])
}

resource "cloudflare_record" "tunnel" {
  for_each = local.proxied_hosts

  zone_id = var.zone_id
  name    = each.value
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.k8s.id}.cfargotunnel.com"
  proxied = true
  ttl     = 1
}

# Custom WAF rule blocking common exploit & secret-leak probes at the edge
resource "cloudflare_ruleset" "waf_custom" {
  zone_id     = var.zone_id
  name        = "Edge WAF hardening"
  description = "Block probes targeting sensitive files and legacy admin paths"
  kind        = "zone"
  phase       = "http_request_firewall_custom"

  rules {
    action      = "block"
    expression  = "(http.request.uri.path contains \"/.env\" or http.request.uri.path contains \"/.git\" or http.request.uri.path contains \"/wp-admin\")"
    description = "Block sensitive path scanners"
    enabled     = true
  }
}

# Edge rate limiting on public API endpoints
resource "cloudflare_ruleset" "api_rate_limit" {
  zone_id     = var.zone_id
  name        = "API rate limit"
  description = "Protect API routes from burst abuse"
  kind        = "zone"
  phase       = "http_ratelimit"

  rules {
    action      = "block"
    expression  = "(starts_with(http.request.uri.path, \"/api/\"))"
    description = "Limit client IP to 120 req/min on /api/"
    enabled     = true

    ratelimit {
      characteristics     = ["cf.colo.id", "ip.src"]
      period              = 60
      requests_per_period = 120
      mitigation_timeout  = 60
    }
  }
}

# Zero Trust Access SSO gate for internal observability UIs
resource "cloudflare_zero_trust_access_application" "ops_dashboards" {
  account_id       = var.account_id
  name             = "Internal Observability Dashboards"
  domain           = "*.ops.${var.domain}"
  type             = "self_hosted"
  session_duration = "12h"
}

resource "cloudflare_zero_trust_access_policy" "ops_allow_domain" {
  account_id     = var.account_id
  application_id = cloudflare_zero_trust_access_application.ops_dashboards.id
  name           = "Allow corporate SSO domain"
  precedence     = 1
  decision       = "allow"

  include {
    email_domain = [var.allowed_email_domain]
  }
}
