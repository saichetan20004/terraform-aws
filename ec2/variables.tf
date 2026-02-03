variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "instance_type" {
  type    = string
  default = "t2.micro"
}

variable "instance_name" {
  type = string
}

variable "ami_id" {
  type = string
}

variable "key_name" {
  description = "Existing AWS key pair name"
  type        = string
}
