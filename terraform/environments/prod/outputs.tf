
output "vpc_id" {
  description = "TaskFlow production VPC ID"
  value       = aws_vpc.taskflow.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value = [
    aws_subnet.public_a.id,
    aws_subnet.public_b.id
  ]
}

output "application_private_subnet_ids" {
  description = "Application private subnet IDs"
  value = [
    aws_subnet.app_private_a.id,
    aws_subnet.app_private_b.id
  ]
}

output "database_private_subnet_ids" {
  description = "Isolated database subnet IDs"
  value = [
    aws_subnet.db_private_a.id,
    aws_subnet.db_private_b.id
  ]
}

output "nat_gateway_ids" {
  description = "NAT Gateway IDs by availability zone"
  value = {
    us_east_1a = aws_nat_gateway.nat_a.id
    us_east_1b = aws_nat_gateway.nat_b.id
  }
}

output "application_route_table_ids" {
  description = "Application route table IDs"
  value = {
    us_east_1a = aws_route_table.private.id
    us_east_1b = aws_route_table.app_private_b.id
  }
}

output "database_route_table_id" {
  description = "Isolated database route table ID"
  value       = aws_route_table.db_private.id
}

output "eks_cluster_name" {
  value = aws_eks_cluster.taskflow.name
}

output "eks_cluster_endpoint" {
  value = aws_eks_cluster.taskflow.endpoint
}

output "eks_cluster_version" {
  value = aws_eks_cluster.taskflow.version
}

output "eks_cluster_arn" {
  value = aws_eks_cluster.taskflow.arn
}

output "eks_node_group_name" {
  value = aws_eks_node_group.taskflow.node_group_name
}

output "eks_node_role_arn" {
  value = aws_iam_role.eks_node.arn
}

output "eks_oidc_provider_arn" {
  value = aws_iam_openid_connect_provider.eks.arn
}