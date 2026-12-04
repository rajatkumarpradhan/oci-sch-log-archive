resource "oci_logging_log_group" "this" {
  compartment_id = var.compartment_ocid
  display_name   = "sch-archive-log-group"
}

resource "oci_logging_log" "app" {
  display_name = "app-events"
  log_group_id = oci_logging_log_group.this.id
  log_type     = "CUSTOM"

  configuration {
    compartment_id = var.compartment_ocid
    source {
      category    = "all"
      resource    = "sch-archive-demo"
      service     = "custom.application"
      source_type = "OCISERVICE"
    }
  }

  retention_duration = 30
}
