variable "region" {
  default = "ap-south-1"
}

variable "efs_name" {
  type = string
}

variable "vpc_cidr" {
  default = "10.20.0.0/16"
}
