variable "name" { type = string }
variable "region" { type = string }
variable "private_ids" { type = list(string) }
variable "cidr" { type = string }
variable "vpc_id" { type = string }
variable "services" { type = map(object({ image = string, port = number, replicas = number })) }
