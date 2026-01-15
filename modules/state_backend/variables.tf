variable "name" { type = string }
variable "tags" {
  type    = map(string)
  default = {}
}

# Optional: set your own names (recommended if you want deterministic naming)
variable "bucket_name" {
  type    = string
  default = null
}

variable "dynamodb_table_name" {
  type    = string
  default = null
}
