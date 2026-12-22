mock_provider "aws" {}
run "fargate_only" {
  command = plan
  assert {
    condition     = length(aws_subnet.private) == 2 && length(aws_nat_gateway.egress) == 2 && length(aws_eks_cluster.workloads) == 0
    error_message = "Esperadas duas zonas e EKS desativado."
  }
  assert {
    condition     = !aws_ecs_service.service["web"].network_configuration[0].assign_public_ip && aws_ecs_service.service["web"].desired_count == 2 && output.internal_targets["web"] == "web.compute-lab.internal:8080"
    error_message = "Revise endereço, réplicas e acesso privado."
  }
}
run "hybrid" {
  command = plan
  variables {
    enable_eks = true
    services = {
      storefront = { image = "demo/store:1", port = 8080, replicas = 3 }
      cart       = { image = "demo/cart:2", port = 8081, replicas = 2 }
    }
  }
  assert {
    condition     = length(aws_ecs_service.service) == 2 && length(aws_eks_node_group.workers) == 1 && !aws_eks_cluster.workloads[0].vpc_config[0].endpoint_public_access && aws_eks_cluster.workloads[0].vpc_config[0].endpoint_private_access
    error_message = "EKS deve ter endpoint privado e um grupo gerenciado."
  }
}
run "repeated_zone" {
  command = plan
  variables {
    zones = ["us-east-1a", "us-east-1a"]
  }
  expect_failures = [var.zones]
}
run "invalid_capacity" {
  command = plan
  variables {
    services = { web = { image = "demo/web:1", port = 8000, replicas = 1 } }
  }
  expect_failures = [var.services]
}
run "mutable_image" {
  command = plan
  variables {
    services = { web = { image = "demo/web:latest", port = 8000, replicas = 2 } }
  }
  expect_failures = [var.services]
}
