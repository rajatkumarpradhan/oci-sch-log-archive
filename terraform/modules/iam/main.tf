resource "oci_identity_policy" "sch_log_archive" {
  compartment_id = var.tenancy_ocid
  name           = "sch-log-archive-policy"
  description    = "Least-privilege grants for the log archive connector"
  statements = [
    "allow any-user to read log-content in compartment id ${var.compartment_ocid} where all {request.principal.type='serviceconnector', request.principal.compartment.id='${var.compartment_ocid}'}",
    "allow any-user to manage objects in compartment id ${var.compartment_ocid} where all {request.principal.type='serviceconnector', request.principal.compartment.id='${var.compartment_ocid}'}",
  ]
}
