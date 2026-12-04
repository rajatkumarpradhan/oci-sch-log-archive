output "connector_id" {
  value = oci_sch_service_connector.log_to_bucket.id
}

output "test_surface" {
  value = {
    source_kind     = one([for s in oci_sch_service_connector.log_to_bucket.source : s.kind])
    target_kind     = one([for t in oci_sch_service_connector.log_to_bucket.target : t.kind])
    rollover_mb     = one([for t in oci_sch_service_connector.log_to_bucket.target : t.batch_rollover_size_in_mbs])
    rollover_ms     = one([for t in oci_sch_service_connector.log_to_bucket.target : t.batch_rollover_time_in_ms])
    prefix          = one([for t in oci_sch_service_connector.log_to_bucket.target : t.object_name_prefix])
    wired_log_group = one([for s in oci_sch_service_connector.log_to_bucket.source : one([for ls in s.log_sources : ls.log_group_id])])
    wired_bucket    = one([for t in oci_sch_service_connector.log_to_bucket.target : t.bucket])
  }
}
