variable "cloudflare_api_token" {
  description = "The API token for Cloudflare"
  type        = string
}
variable "cloudflare_account_id" {
  description = "The Cloudflare account ID"
  type        = string
}
variable "domain" {
  description = "The domain name for the load balancer"
  type        = string
}
variable "cloudflare_zone_id" {
  description = "Cloudflare Zone ID"
  type        = string
}
variable "asia_origin_hostname" {
  description = "The hostname of the Asia origin server"
  type        = string
}
variable "europe_origin_hostname" {
  description = "The hostname of the Europe origin server"
  type        = string
}
variable "usa_origin_hostname" {
  description = "The hostname of the USA origin server"
  type        = string
}
variable "notification_email" {
  description = "Email address for load balancer notifications"
  type        = string
}
variable "health_check_region" {
  description = "The region to use for health checks"
  type        = string # Default to West North America
}
