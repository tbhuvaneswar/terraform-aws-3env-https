variable "name" { type = string }

variable "private_subnet_ids" { type = list(string) }
variable "app_sg_id" { type = string }
variable "target_group_arn" { type = string }

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "desired_capacity" { type = number }
variable "min_size" { type = number }
variable "max_size" { type = number }

variable "tags" {
  type    = map(string)
  default = {}
}
