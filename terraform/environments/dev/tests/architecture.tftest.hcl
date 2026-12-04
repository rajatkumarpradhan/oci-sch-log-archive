mock_provider "oci" {}

variables {
  region           = "ap-mumbai-1"
  tenancy_ocid     = "ocid1.tenancy.oc1..tftest"
  compartment_ocid = "ocid1.compartment.oc1..tftest"
  alarm_email      = "tftest@example.com"
  bucket_name      = "log-archive-tftest"
  namespace        = "tftestns"
  retention_days   = 365
}

run "source_is_logging" {
  command = plan
  assert {
    condition     = module.connector.test_surface.source_kind == "logging"
    error_message = "connector source must be logging"
  }
}

run "target_is_object_storage" {
  command = plan
  assert {
    condition     = module.connector.test_surface.target_kind == "objectStorage"
    error_message = "connector target must be objectStorage"
  }
}

run "rollover_bounds" {
  command = plan
  assert {
    condition     = tonumber(module.connector.test_surface.rollover_mb) <= 100 && tonumber(module.connector.test_surface.rollover_ms) <= 420000
    error_message = "batch rollover must stay within SCH limits (100 MB / 7 min)"
  }
}

run "prefix_set" {
  command = plan
  assert {
    condition     = module.connector.test_surface.prefix == "logs/"
    error_message = "objects must land under the logs/ prefix"
  }
}

run "bucket_is_private_and_tiered" {
  command = plan
  assert {
    condition     = module.storage.test_surface.access_type == "NoPublicAccess" && module.storage.test_surface.auto_tiering == "InfrequentAccess"
    error_message = "archive bucket must be private with auto-tiering"
  }
}

run "retention_one_year" {
  command = plan
  assert {
    condition     = tonumber(module.storage.test_surface.retention_amt) == 1
    error_message = "retention rule must be 1 year for 365 days"
  }
}

run "alarm_and_iam_wired" {
  command = apply
  assert {
    condition     = module.monitoring.test_surface.severity == "CRITICAL" && module.monitoring.test_surface.namespace == "oci_service_connector_hub" && tonumber(module.monitoring.test_surface.dest_count) == 1
    error_message = "alarm must be CRITICAL on the SCH namespace with one destination"
  }
  assert {
    condition     = tonumber(module.iam.test_surface.statements) == 2 && module.iam.test_surface.scoped
    error_message = "IAM policy must hold two serviceconnector-scoped statements"
  }
  assert {
    condition     = module.monitoring.test_surface.dest_is_topic
    error_message = "alarm destination must be the ONS topic"
  }
}
