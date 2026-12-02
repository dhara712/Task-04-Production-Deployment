output "pages_project_name" {
  description = "Name of the Cloudflare Pages project defined in Terraform."
  value       = cloudflare_pages_project.interntrack_web.name
}

output "pages_subdomain_url" {
  description = "Expected HTTPS subdomain URL on Cloudflare Pages."
  value       = "https://${cloudflare_pages_project.interntrack_web.subdomain}"
}

output "supabase_project_id" {
  description = "Reference ID of the Supabase project defined in Terraform."
  value       = supabase_project.interntrack_backend.id
}
