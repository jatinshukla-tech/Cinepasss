variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "team_name" {
  type    = string
  default = "jatinteam"
}

variable "bucket_suffix" {
  type        = string
  description = "Unique suffix for S3 buckets"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "ssh_key_name" {
  type        = string
  description = "Existing AWS EC2 key pair name"
}

variable "admin_ip_cidr" {
  type        = string
  description = "Your public IP address with /32"
}

variable "ami_id" {
  type        = string
  default     = ""
  description = "Optional Amazon Linux 2023 AMI ID"
}