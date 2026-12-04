output "archive_bucket" {
  value = module.storage.bucket_name
}

output "connector_id" {
  value = module.connector.connector_id
}

output "alarm_id" {
  value = module.monitoring.alarm_id
}
