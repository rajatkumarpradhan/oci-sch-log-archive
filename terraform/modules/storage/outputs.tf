output "bucket_name" {
  value = oci_objectstorage_bucket.archive.name
}

output "namespace" {
  value = oci_objectstorage_bucket.archive.namespace
}

output "test_surface" {
  value = {
    access_type   = oci_objectstorage_bucket.archive.access_type
    auto_tiering  = oci_objectstorage_bucket.archive.auto_tiering
    retention_amt = one([for r in oci_objectstorage_bucket.archive.retention_rules : one([for d in r.duration : d.time_amount])])
  }
}
