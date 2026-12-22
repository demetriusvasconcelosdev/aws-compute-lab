locals {
  principals = var.enable_eks ? { control = "eks.amazonaws.com", nodes = "ec2.amazonaws.com" } : {}
  policies = var.enable_eks ? {
    AmazonEKSClusterPolicy             = "control"
    AmazonEKSWorkerNodePolicy          = "nodes"
    AmazonEKS_CNI_Policy               = "nodes"
    AmazonEC2ContainerRegistryReadOnly = "nodes"
  } : {}
}
resource "aws_iam_role" "eks" {
  for_each = local.principals
  name     = "${var.name}-${each.key}"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Action = "sts:AssumeRole", Effect = "Allow", Principal = { Service = each.value } }]
  })
}
resource "aws_iam_role_policy_attachment" "eks" {
  for_each   = local.policies
  role       = aws_iam_role.eks[each.value].name
  policy_arn = "arn:aws:iam::aws:policy/${each.key}"
}
resource "aws_eks_cluster" "workloads" {
  count    = var.enable_eks ? 1 : 0
  name     = var.name
  role_arn = aws_iam_role.eks["control"].arn
  vpc_config {
    subnet_ids              = local.private_ids
    endpoint_private_access = true
    endpoint_public_access  = false
  }
  access_config {
    authentication_mode                         = "API"
    bootstrap_cluster_creator_admin_permissions = true
  }
  depends_on = [aws_iam_role_policy_attachment.eks]
}
resource "aws_eks_node_group" "workers" {
  count           = var.enable_eks ? 1 : 0
  cluster_name    = aws_eks_cluster.workloads[0].name
  node_group_name = "general"
  node_role_arn   = aws_iam_role.eks["nodes"].arn
  subnet_ids      = local.private_ids
  instance_types  = ["t3.medium"]
  scaling_config {
    desired_size = 2
    min_size     = 2
    max_size     = 4
  }
  depends_on = [aws_route_table_association.workloads, aws_route_table_association.edge, aws_iam_role_policy_attachment.eks]
}
