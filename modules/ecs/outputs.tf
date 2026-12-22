output "workloads" {
  value = { for key, service in aws_ecs_service.service : key => {
    replicas = service.desired_count
    public   = service.network_configuration[0].assign_public_ip
    target   = "${key}.${var.name}.internal:${var.services[key].port}"
  } }
}
