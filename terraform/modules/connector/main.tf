resource "oci_sch_service_connector" "log_to_bucket" {
  compartment_id = var.compartment_ocid
  display_name   = "log-to-archive"
  description    = "Ship Logging records into the archive bucket"

  source {
    kind = "logging"
    log_sources {
      compartment_id = var.compartment_ocid
      log_group_id   = var.log_group_id
      log_id         = var.log_id
    }
  }

  target {
    kind                       = "objectStorage"
    bucket                     = var.bucket_name
    namespace                  = var.namespace
    object_name_prefix         = "logs/"
    batch_rollover_size_in_mbs = 100
    batch_rollover_time_in_ms  = 420000
  }
}
