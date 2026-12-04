output "alarm_id" {
  value = oci_monitoring_alarm.sch_errors.id
}

output "topic_id" {
  value = oci_ons_notification_topic.alerts.id
}

output "test_surface" {
  value = {
    severity      = oci_monitoring_alarm.sch_errors.severity
    namespace     = oci_monitoring_alarm.sch_errors.namespace
    dest_count    = length(oci_monitoring_alarm.sch_errors.destinations)
    dest_is_topic = one([for d in oci_monitoring_alarm.sch_errors.destinations : d]) == oci_ons_notification_topic.alerts.id
    sub_protocol  = oci_ons_subscription.email.protocol
  }
}
