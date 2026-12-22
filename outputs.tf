output "internal_targets" {
  value = { for name, service in var.services : name => "${name}.${var.name}.internal:${service.port}" }
}
output "eks_name" {
  value = one(aws_eks_cluster.workloads[*].name)
}
output "vpc_id" {
  value = aws_vpc.main.id
}
