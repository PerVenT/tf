output "service_account_email" {
  description = "Email GSA для анотації ServiceAccount External Secrets Operator (cluster-vars.eso_gsa_email)"
  value       = google_service_account.eso_reader.email
}

output "secret_names" {
  description = "Повні resource names створених секретів у GCP Secret Manager"
  value       = { for k, v in google_secret_manager_secret.this : k => v.name }
}
