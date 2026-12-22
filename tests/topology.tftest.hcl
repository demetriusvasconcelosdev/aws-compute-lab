mock_provider "aws" {}
run "fargate_only" {
  command = plan
  assert {
    condition     = length(module.network.zones) == 2 && module.network.nat_zones == module.network.zones && length(module.eks.endpoints) == 0
    error_message = "Esperadas duas zonas e EKS desativado."
  }
  assert {
    condition     = !module.ecs.workloads["web"].public && module.ecs.workloads["web"].replicas == 2 && output.internal_targets["web"] == "web.compute-lab.internal:8080"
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
    condition     = length(module.ecs.workloads) == 2 && module.eks.worker_groups == 1 && !module.eks.endpoints[0].public && module.eks.endpoints[0].private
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
run "invalid_port" {
  command = plan
  variables {
    services = { web = { image = "demo/web:1", port = 70000, replicas = 3 } }
  }
  expect_failures = [var.services]
}
run "mismatched_region" {
  command = plan
  variables {
    zones = ["us-east-1a", "us-west-2b"]
  }
  expect_failures = [var.zones]
}
