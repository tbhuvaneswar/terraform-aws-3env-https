variable "hosted_zone_id" { type = string }
variable "record_name" {
  type        = string
  description = "FQDN record to create (e.g., app-dev.example.com)"
}

variable "alb_dns_name" { type = string }
variable "alb_zone_id" { type = string }

variable "tags" {
  type    = map(string)
  default = {}
}
