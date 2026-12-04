resource "oci_ons_notification_topic" "alerts" {
  compartment_id = var.compartment_ocid
  name           = "sch-log-archive-alerts"
}

resource "oci_ons_subscription" "email" {
  compartment_id = var.compartment_ocid
  topic_id       = oci_ons_notification_topic.alerts.id
  protocol       = "EMAIL"
  endpoint       = var.alarm_email
}

resource "oci_monitoring_alarm" "sch_errors" {
  compartment_id        = var.compartment_ocid
  display_name          = "sch-log-archive-source-errors"
  metric_compartment_id = var.compartment_ocid
  namespace             = "oci_service_connector_hub"
  query                 = "SchSourceTransferErrors[1m].sum() > 0"
  severity              = "CRITICAL"
  is_enabled            = true
  destinations          = [oci_ons_notification_topic.alerts.id]
  pending_duration      = "PT5M"
  body                  = "Service connector failed to transfer log records; check target bucket and IAM."
}
