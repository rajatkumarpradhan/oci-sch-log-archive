output "policy_id" {
  value = oci_identity_policy.sch_log_archive.id
}

output "test_surface" {
  value = {
    statements = length(oci_identity_policy.sch_log_archive.statements)
    scoped     = alltrue([for s in oci_identity_policy.sch_log_archive.statements : can(regex("serviceconnector", s))])
  }
}
