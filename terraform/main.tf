# InternTrack - Production-Shaped Infrastructure as Code (Reference Templates)
# NOTE: These templates represent the proposed IaC design for Task 04.
# They have NOT been applied with `terraform apply` and do not provision paid resources.

terraform {
  required_version = ">= 1.6.0"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
    supabase = {
      source  = "supabase/supabase"
      version = "~> 1.0"
    }
  }
}

# Providers read API tokens securely from environment variables:
# - CLOUDFLARE_API_TOKEN
# - SUPABASE_ACCESS_TOKEN
provider "cloudflare" {}

provider "supabase" {}

# -----------------------------------------------------------------------------
# 1. TERRAFORM-MANAGED RESOURCE DEFINITION: Cloudflare Pages Project
#    Purpose: Defines the static frontend hosting project, build command,
#    output directory (`dist`), and non-secret frontend environment variables.
#    Managed Service Runtime: Cloudflare automatically operates the global CDN,
#    HTTPS/SSL certificates, and `_headers` / `_redirects` edge rules.
# -----------------------------------------------------------------------------
resource "cloudflare_pages_project" "interntrack_web" {
  account_id        = var.cloudflare_account_id
  name              = var.pages_project_name
  production_branch = var.production_branch

  build_config = {
    build_command   = "npm run build"
    destination_dir = "dist"
    root_dir        = ""
    build_caching   = true
  }

  deployment_configs = {
    production = {
      environment_variables = {
        VITE_SUPABASE_URL      = var.vite_supabase_url
        VITE_SUPABASE_ANON_KEY = var.vite_supabase_anon_key
      }
    }
    preview = {
      environment_variables = {
        VITE_SUPABASE_URL      = var.vite_supabase_url
        VITE_SUPABASE_ANON_KEY = var.vite_supabase_anon_key
      }
    }
  }
}

# -----------------------------------------------------------------------------
# 2. TERRAFORM-MANAGED RESOURCE DEFINITION: Supabase Project
#    Purpose: Defines the managed PostgreSQL database & Auth project shell
#    for InternTrack (`profiles`, `tasks`, `submissions` tables via schema.sql).
#    Managed Service Runtime: Supabase operates PostgreSQL, GoTrue Auth,
#    PostgREST API, Row Level Security (RLS), and (on paid tiers) backups.
# -----------------------------------------------------------------------------
resource "supabase_project" "interntrack_backend" {
  organization_id         = var.supabase_organization_id
  name                    = var.supabase_project_name
  database_password       = var.supabase_db_password
  region                  = var.supabase_region
  instance_size           = var.supabase_instance_size
  legacy_api_keys_enabled = false

  lifecycle {
    ignore_changes = [database_password]
  }
}
