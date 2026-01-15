variable "name" { type = string }
variable "vpc_id" { type = string }
variable "public_subnet_ids" { type = list(string) }
variable "alb_sg_id" { type = string }

variable "target_port" {
  type    = number
  default = 80
}

variable "health_check_path" {
  type    = string
  default = "/"
}

variable "enable_https" {
  type    = bool
  default = false
}

variable "certificate_arn" {
  type        = string
  default     = null
  description = "ACM certificate ARN (required when enable_https=true)"
}

variable "tags" {
  type    = map(string)
  default = {}
}
