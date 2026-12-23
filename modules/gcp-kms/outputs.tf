output "crypto_key_id" {
  description = "Повний resource ID ключа для .sops.yaml (gcp_kms)"
  value       = google_kms_crypto_key.this.id
}

output "keyring_id" {
  description = "Повний resource ID KeyRing"
  value       = google_kms_key_ring.this.id
}

output "service_account_email" {
  description = "Email GSA з правом cryptoKeyDecrypter (для GKE WI або pipe-генерації ключа)"
  value       = google_service_account.flux_decrypt.email
}
