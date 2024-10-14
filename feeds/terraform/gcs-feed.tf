/**
 * Google SecOps Log Feed — GCS Ingestion
 * Study Notes
 *
 * Learning: SecOps ingests logs via "feeds" — configured ingestion pipelines.
 * Three main feed types:
 * 1. GCS pull: SecOps polls a GCS bucket for new log files
 * 2. Pub/Sub push: logs are published to Pub/Sub, SecOps subscribes
 * 3. API pull: SecOps calls third-party APIs (Okta, CrowdStrike, etc.)
 *
 * For GCS feeds, the SecOps service account needs Storage Object Viewer
 * on your log bucket. The service account is unique per SecOps instance —
 * you get it from the SecOps UI under SIEM Settings → Feeds.
 *
 * NOTE: The google_chronicle_* Terraform resources are part of the
 * Google Security Operations Terraform provider — separate from google/google-beta.
 * Provider: https://registry.terraform.io/providers/hashicorp/google/latest
 */

# Grant SecOps service account access to the log archive bucket
resource "google_storage_bucket_iam_member" "secops_reader" {
  bucket = var.log_archive_bucket
  role   = "roles/storage.objectViewer"
  # This service account is unique to your SecOps instance
  # Get it from: SecOps UI → SIEM Settings → Feeds → Get Service Account
  member = "serviceAccount:${var.secops_service_account}"
}

# Pub/Sub topic for real-time log streaming to SecOps
resource "google_pubsub_topic" "secops_logs" {
  project = var.project_id
  name    = "secops-log-stream"

  message_retention_duration = "86400s"  # 24h retention
}

resource "google_pubsub_subscription" "secops_subscription" {
  project = var.project_id
  name    = "secops-log-stream-sub"
  topic   = google_pubsub_topic.secops_logs.name

  # SecOps pulls from this subscription
  ack_deadline_seconds = 60
}

# IAM: grant SecOps SA permission to pull from the subscription
resource "google_pubsub_subscription_iam_member" "secops_subscriber" {
  project      = var.project_id
  subscription = google_pubsub_subscription.secops_subscription.name
  role         = "roles/pubsub.subscriber"
  member       = "serviceAccount:${var.secops_service_account}"
}

variable "project_id"            { type = string }
variable "log_archive_bucket"    { type = string }
variable "secops_service_account" {
  type        = string
  description = "SecOps service account — get from SecOps UI → SIEM Settings → Feeds → Get Service Account"
}
