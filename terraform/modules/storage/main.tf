locals {
  retention_years  = floor(var.retention_days / 365)
  retention_amount = local.retention_years >= 1 ? local.retention_years : 1
  retention_unit   = "YEARS"
}

resource "oci_objectstorage_bucket" "archive" {
  compartment_id = var.compartment_ocid
  name           = var.bucket_name
  namespace      = var.namespace
  access_type    = "NoPublicAccess"
  auto_tiering   = "InfrequentAccess"

  retention_rules {
    display_name = "archive-retention"
    duration {
      time_amount = local.retention_amount
      time_unit   = local.retention_unit
    }
  }

  freeform_tags = {
    project = "oci-sch-log-archive"
  }
}
