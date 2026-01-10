# Define the three regional origin pools

# Asia Pool
resource "cloudflare_load_balancer_pool" "asia_pool" {
  account_id = var.cloudflare_account_id
  name       = "asia-pool"
  
  origins {
    name    = "asia-alb"
    address = var.asia_origin_hostname
    enabled = true
    header {
      header = "Host"
      values = [var.domain]
    }
  }
  
  description        = "Asia region origin pool"
  enabled            = true
  minimum_origins    = 1
  notification_email = var.notification_email
  
  # Single region for health checks to reduce costs
  check_regions = [var.health_check_region]
}

# Europe Pool
resource "cloudflare_load_balancer_pool" "europe_pool" {
  account_id = var.cloudflare_account_id
  name       = "europe-pool"
  
  origins {
    name    = "europe-alb"
    address = var.europe_origin_hostname
    enabled = true
    header {
      header = "Host"
      values = [var.domain]
    }
  }
  
  description        = "Europe region origin pool"
  enabled            = true
  minimum_origins    = 1
  notification_email = var.notification_email
  
  # Single region for health checks to reduce costs
  check_regions = [var.health_check_region]
}

# USA Pool
resource "cloudflare_load_balancer_pool" "usa_pool" {
  account_id = var.cloudflare_account_id
  name       = "usa-pool"
  
  origins {
    name    = "usa-alb"
    address = var.usa_origin_hostname
    enabled = true
    header {
      header = "Host"
      values = [var.domain]
    }
  }
  
  description        = "USA region origin pool"
  enabled            = true
  minimum_origins    = 1
  notification_email = var.notification_email
  
  # Single region for health checks to reduce costs
  check_regions = [var.health_check_region]
}

# Load Balancer with Geo Steering
resource "cloudflare_load_balancer" "geo_lb" {
  zone_id = var.cloudflare_zone_id
  name    = "${var.domain}"
  
  # Default fallback pools (all pools in priority order)
  default_pool_ids = [
    cloudflare_load_balancer_pool.usa_pool.id,
    cloudflare_load_balancer_pool.europe_pool.id,
    cloudflare_load_balancer_pool.asia_pool.id,
  ]
  
  # Fallback pool (used when all others fail)
  fallback_pool_id = cloudflare_load_balancer_pool.usa_pool.id
  
  description = "Geo-steering load balancer for ${var.domain}"
  ttl         = 30
  proxied     = true
  enabled     = true
  
  # Geo-steering configuration
  steering_policy = "geo"
  
  # Regional steering - route traffic based on user location
  region_pools {
    region = "SEAS"  # Southeast Asia
    pool_ids = [
      cloudflare_load_balancer_pool.asia_pool.id,
      cloudflare_load_balancer_pool.europe_pool.id,
    ]
  }
  
  region_pools {
    region = "NEAS"  # Northeast Asia
    pool_ids = [
      cloudflare_load_balancer_pool.asia_pool.id,
      cloudflare_load_balancer_pool.usa_pool.id,
    ]
  }
  
  region_pools {
    region = "WEUR"  # Western Europe
    pool_ids = [
      cloudflare_load_balancer_pool.europe_pool.id,
      cloudflare_load_balancer_pool.usa_pool.id,
    ]
  }
  
  region_pools {
    region = "EEUR"  # Eastern Europe
    pool_ids = [
      cloudflare_load_balancer_pool.europe_pool.id,
      cloudflare_load_balancer_pool.asia_pool.id,
    ]
  }
  
  region_pools {
    region = "WNAM"  # Western North America
    pool_ids = [
      cloudflare_load_balancer_pool.usa_pool.id,
      cloudflare_load_balancer_pool.asia_pool.id,
    ]
  }
  
  region_pools {
    region = "ENAM"  # Eastern North America
    pool_ids = [
      cloudflare_load_balancer_pool.usa_pool.id,
      cloudflare_load_balancer_pool.europe_pool.id,
    ]
  }
  
  # Session affinity (optional - keeps users on same server)
  session_affinity = "cookie"
  session_affinity_ttl = 1800
}