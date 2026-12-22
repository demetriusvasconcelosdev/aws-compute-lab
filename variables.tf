variable "name" {
  type    = string
  default = "compute-lab"
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,21}[a-z0-9]$", var.name))
    error_message = "Use entre 3 e 23 caracteres minúsculos, números ou hífens."
  }
}
variable "region" {
  type    = string
  default = "us-east-1"
}
variable "zones" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b"]
  validation {
    condition     = length(var.zones) == 2 && length(distinct(var.zones)) == 2 && alltrue([for z in var.zones : startswith(z, var.region) && length(z) == length(var.region) + 1])
    error_message = "Selecione duas zonas distintas da região."
  }
}
variable "enable_eks" {
  type    = bool
  default = false
}
variable "services" {
  description = "Serviços HTTP privados em Fargate. A aplicação deve escutar a porta indicada."
  type = map(object({
    image    = string
    port     = number
    replicas = number
  }))
  default = {
    web = {
      image    = "docker.io/nginxinc/nginx-unprivileged:1.27.5-alpine"
      port     = 8080
      replicas = 2
    }
  }
  validation {
    condition = length(var.services) > 0 && alltrue([for name, s in var.services :
    can(regex("^[a-z][a-z0-9-]{0,19}$", name)) && can(regex("(:[a-zA-Z0-9._-]+|@sha256:[a-f0-9]{64})$", s.image)) && !endswith(s.image, ":latest") && s.port >= 1024 && s.port <= 65535 && floor(s.port) == s.port && s.replicas >= 2 && s.replicas <= 6 && floor(s.replicas) == s.replicas])
    error_message = "Use serviços nomeados, imagem versionada, porta inteira de 1024 a 65535 e 2 a 6 réplicas."
  }
}
