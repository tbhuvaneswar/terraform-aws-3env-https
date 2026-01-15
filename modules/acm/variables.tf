variable "name" { type = string }

variable "domain_name" {
  type        = string
  description = "FQDN to issue a certificate for (e.g., app-dev.example.com)"
}

variable "hosted_zone_id" {
  type        = string
  description = "Route53 Hosted Zone ID where the validation records will be created"
}

variable "tags" {
  type    = map(string)
  default = {}
}
