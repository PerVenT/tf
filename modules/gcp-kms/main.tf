# Cloud KMS KeyRing + CryptoKey + GSA з мінімальною роллю cryptoKeyDecrypter для Flux SOPS.
# ВАЖЛИВО: модуль НІКОЛИ не створює google_service_account_key, щоб приватний JSON-ключ не потрапляв у tfstate.

resource "google_project_service" "kms" {
  count              = var.enable_api ? 1 : 0
  project            = var.project_id
  service            = "cloudkms.googleapis.com"
  disable_on_destroy = false
}

resource "google_kms_key_ring" "this" {
  depends_on = [google_project_service.kms]
  project    = var.project_id
  name       = var.keyring_name
  location   = var.location
}

resource "google_kms_crypto_key" "this" {
  name            = var.key_name
  key_ring        = google_kms_key_ring.this.id
  purpose         = "ENCRYPT_DECRYPT"
  rotation_period = var.rotation_period

  version_template {
    algorithm = "GOOGLE_SYMMETRIC_ENCRYPTION"
  }
}

resource "google_service_account" "flux_decrypt" {
  project      = var.project_id
  account_id   = var.service_account_id
  display_name = "Flux SOPS KMS Decrypter (${var.key_name})"
}

# Найменші привілеї: кластер може ЛИШЕ розшифровувати цим конкретним ключем (без encrypt і без Secret Manager)
resource "google_kms_crypto_key_iam_member" "flux_decrypter" {
  crypto_key_id = google_kms_crypto_key.this.id
  role          = "roles/cloudkms.cryptoKeyDecrypter"
  member        = "serviceAccount:${google_service_account.flux_decrypt.email}"
}

# Для GKE кластерів — безключовий доступ через GKE Workload Identity
resource "google_service_account_iam_member" "workload_identity" {
  count              = var.gke_workload_identity_enabled ? 1 : 0
  service_account_id = google_service_account.flux_decrypt.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[${var.k8s_namespace}/${var.k8s_service_account}]"
}
