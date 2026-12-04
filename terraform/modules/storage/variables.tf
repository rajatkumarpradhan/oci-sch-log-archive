variable "compartment_ocid" {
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
