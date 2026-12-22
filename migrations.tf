moved {
  from = aws_vpc.main
  to   = module.network.aws_vpc.main
}

moved {
  from = aws_internet_gateway.edge
  to   = module.network.aws_internet_gateway.edge
}

moved {
  from = aws_subnet.public
  to   = module.network.aws_subnet.public
}

moved {
  from = aws_subnet.private
  to   = module.network.aws_subnet.private
}

moved {
  from = aws_route_table.edge
  to   = module.network.aws_route_table.edge
}

moved {
  from = aws_route_table_association.edge
  to   = module.network.aws_route_table_association.edge
}

moved {
  from = aws_eip.nat
  to   = module.network.aws_eip.nat
}

moved {
  from = aws_nat_gateway.egress
  to   = module.network.aws_nat_gateway.egress
}

moved {
  from = aws_route_table.private
  to   = module.network.aws_route_table.private
}

moved {
  from = aws_route_table_association.workloads
  to   = module.network.aws_route_table_association.workloads
}

moved {
  from = aws_ecs_cluster.main
  to   = module.ecs.aws_ecs_cluster.main
}

moved {
  from = aws_iam_role.execution
  to   = module.ecs.aws_iam_role.execution
}

moved {
  from = aws_iam_role_policy_attachment.execution
  to   = module.ecs.aws_iam_role_policy_attachment.execution
}

moved {
  from = aws_security_group.services
  to   = module.ecs.aws_security_group.services
}

moved {
  from = aws_service_discovery_private_dns_namespace.internal
  to   = module.ecs.aws_service_discovery_private_dns_namespace.internal
}

moved {
  from = aws_service_discovery_service.dns
  to   = module.ecs.aws_service_discovery_service.dns
}

moved {
  from = aws_cloudwatch_log_group.logs
  to   = module.ecs.aws_cloudwatch_log_group.logs
}

moved {
  from = aws_ecs_task_definition.service
  to   = module.ecs.aws_ecs_task_definition.service
}

moved {
  from = aws_ecs_service.service
  to   = module.ecs.aws_ecs_service.service
}

moved {
  from = aws_iam_role.eks
  to   = module.eks.aws_iam_role.eks
}

moved {
  from = aws_iam_role_policy_attachment.eks
  to   = module.eks.aws_iam_role_policy_attachment.eks
}

moved {
  from = aws_eks_cluster.workloads
  to   = module.eks.aws_eks_cluster.workloads
}

moved {
  from = aws_eks_node_group.workers
  to   = module.eks.aws_eks_node_group.workers
}
