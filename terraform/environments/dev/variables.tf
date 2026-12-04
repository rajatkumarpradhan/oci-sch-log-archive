variable "region" {
  type = string
}

variable "tenancy_ocid" {
  type = string
}

variable "compartment_ocid" {
  type = string
}

variable "alarm_email" {
  type = string
}

variable "bucket_name" {
  type = string
}

variable "namespace" {
  type = string
}

variable "retention_days" {
  type    = number
  default = 365
}

variable "user_ocid" {
  type    = string
  default = null
}

variable "fingerprint" {
  type    = string
  default = null
}

variable "private_key_path" {
  type    = string
  default = null
}
