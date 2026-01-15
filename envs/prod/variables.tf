variable "aws_region" { type = string }
variable "env" { type = string }

variable "vpc_cidr" { type = string }
variable "azs" { type = list(string) }
variable "public_subnet_cidrs" { type = list(string) }
variable "private_subnet_cidrs" { type = list(string) }

variable "instance_type" { type = string }

variable "desired_capacity" { type = number }
variable "min_size" { type = number }
variable "max_size" { type = number }

# Remote state bootstrap (optional)
variable "enable_state_backend" {
  type    = bool
  default = true
}

variable "state_bucket_name" {
  type    = string
  default = null
}

variable "state_lock_table_name" {
  type    = string
  default = null
}

variable "tags" {
  type    = map(string)
  default = {}
}

# HTTPS + DNS (optional)
variable "enable_https" {
  type    = bool
  default = false
}

variable "domain_name" {
  type        = string
  default     = null
  description = "FQDN to point to the ALB (e.g., app-dev.example.com). Requires hosted_zone_id."
}

variable "hosted_zone_id" {
  type        = string
  default     = null
  description = "Route53 Hosted Zone ID for domain_name."
}
