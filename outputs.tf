output "internal_targets" { value = { for name, service in module.ecs.workloads : name => service.target } }
output "eks_name" { value = module.eks.cluster }
output "vpc_id" { value = module.network.id }
