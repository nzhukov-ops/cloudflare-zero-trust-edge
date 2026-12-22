output "tunnel_id" {
  value = cloudflare_zero_trust_tunnel_cloudflared.k8s.id
}

output "tunnel_cname" {
  value = "${cloudflare_zero_trust_tunnel_cloudflared.k8s.id}.cfargotunnel.com"
}

output "proxied_fqdns" {
  value = [for h in local.proxied_hosts : "${h}.${var.domain}"]
}
