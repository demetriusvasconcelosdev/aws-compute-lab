output "cluster" { value = one(aws_eks_cluster.workloads[*].name) }
output "worker_groups" { value = length(aws_eks_node_group.workers) }
output "endpoints" {
  value = [for cluster in aws_eks_cluster.workloads : {
    public  = cluster.vpc_config[0].endpoint_public_access
    private = cluster.vpc_config[0].endpoint_private_access
  }]
}
