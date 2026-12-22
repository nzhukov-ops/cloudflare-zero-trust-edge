variable "account_id" {
  description = "Cloudflare account ID."
  type        = string
}

variable "zone_id" {
  description = "Cloudflare DNS zone ID for the primary domain."
  type        = string
}

variable "domain" {
  description = "Primary domain managed in Cloudflare."
  type        = string
  default     = "example.com"
}

variable "tunnel_name" {
  description = "Name of the Zero Trust tunnel."
  type        = string
  default     = "acme-k8s-edge"
}

variable "allowed_email_domain" {
  description = "Corporate email domain permitted through Cloudflare Access SSO."
  type        = string
  default     = "example.com"
}
