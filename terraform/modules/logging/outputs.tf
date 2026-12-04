output "log_group_id" {
  value = oci_logging_log_group.this.id
}

output "log_id" {
  value = oci_logging_log.app.id
}

output "test_surface" {
  value = {
    log_type     = oci_logging_log.app.log_type
    retention_30 = oci_logging_log.app.retention_duration
  }
}
