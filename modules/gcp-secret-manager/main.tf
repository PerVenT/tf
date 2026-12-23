# GCP Secret Manager (тільки контейнери секретів) + GSA з мінімальною роллю secretAccessor + GKE Workload Identity для ESO.
# ВАЖЛИВО: модуль НІКОЛИ не створює google_secret_manager_secret_version і google_service_account_key —
# жоден plaintext-секрет і жоден приватний ключ не потрапляють у tfstate.

resource "google_project_service" "secretmanager" {
  count              = var.enable_api ? 1 : 0
  project            = var.project_id
  service            = "secretmanager.googleapis.com"
  disable_on_destroy = false
}

resource "google_secret_manager_secret" "this" {
  for_each   = var.secret_ids
  depends_on = [google_project_service.secretmanager]

  project   = var.project_id
  secret_id = each.value

  replication {
    auto {}
  }
}

resource "google_service_account" "eso_reader" {
  project      = var.project_id
  account_id   = var.service_account_id
  display_name = "External Secrets Operator (read-only Secret Manager)"
}

# Найменші привілеї: ESO читає ТІЛЬКИ явно перелічені секрети (не весь проєкт)
resource "google_secret_manager_secret_iam_member" "accessor" {
  for_each = google_secret_manager_secret.this

  project   = var.project_id
  secret_id = each.value.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.eso_reader.email}"
}

# Безключовий доступ із GKE через Workload Identity (0 JSON-ключів)
resource "google_service_account_iam_member" "workload_identity" {
  service_account_id = google_service_account.eso_reader.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[${var.k8s_namespace}/${var.k8s_service_account}]"
}
