module "storage" {
  source           = "../../modules/storage"
  compartment_ocid = var.compartment_ocid
  bucket_name      = var.bucket_name
  namespace        = var.namespace
  retention_days   = var.retention_days
}

module "logging" {
  source           = "../../modules/logging"
  compartment_ocid = var.compartment_ocid
}

module "connector" {
  source           = "../../modules/connector"
  compartment_ocid = var.compartment_ocid
  log_group_id     = module.logging.log_group_id
  log_id           = module.logging.log_id
  bucket_name      = module.storage.bucket_name
  namespace        = module.storage.namespace
}

module "iam" {
  source           = "../../modules/iam"
  compartment_ocid = var.compartment_ocid
  tenancy_ocid     = var.tenancy_ocid
}

module "monitoring" {
  source           = "../../modules/monitoring"
  compartment_ocid = var.compartment_ocid
  alarm_email      = var.alarm_email
  connector_id     = module.connector.connector_id
}
