output "id" { value = aws_vpc.main.id }
output "cidr" { value = aws_vpc.main.cidr_block }
output "private_ids" {
  value      = local.private_ids
  depends_on = [aws_route_table_association.workloads, aws_route_table_association.edge]
}
output "zones" { value = keys(aws_subnet.private) }
output "nat_zones" { value = keys(aws_nat_gateway.egress) }
