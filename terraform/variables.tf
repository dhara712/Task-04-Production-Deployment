# Input Variables for InternTrack Terraform Configuration
# Real values must be passed via environment variables or a local `terraform.tfvars` file (ignored by Git).

variable "cloudflare_account_id" {
  description = "Cloudflare Account ID where the Pages project is defined."
  type        = string
}

variable "pages_project_name" {
  description = "Cloudflare Pages project name (generates <name>.pages.dev)."
  type        = string
  default     = "interntrack-prod"
}

variable "production_branch" {
  description = "Git branch used for production deployments."
  type        = string
  default     = "main"
}

variable "supabase_organization_id" {
  description = "Supabase Organization slug/ID from dashboard settings."
  type        = string
}

variable "supabase_project_name" {
  description = "Display name of the Supabase project."
  type        = string
  default     = "interntrack-db"
}

variable "supabase_region" {
  description = "Cloud region for the Supabase PostgreSQL database (e.g. ap-south-1 for Mumbai)."
  type        = string
  default     = "ap-south-1"
}

variable "supabase_instance_size" {
  description = "Compute instance size for the Supabase project."
  type        = string
  default     = "micro"
}

variable "supabase_db_password" {
  description = "Database password for the Supabase PostgreSQL instance (stored securely, never committed)."
  type        = string
  sensitive   = true
}

variable "vite_supabase_url" {
  description = "Public Supabase project URL injected into the frontend build."
  type        = string
}

variable "vite_supabase_anon_key" {
  description = "Public Supabase anon key safe for browser usage when RLS is enabled."
  type        = string
  sensitive   = true
}
