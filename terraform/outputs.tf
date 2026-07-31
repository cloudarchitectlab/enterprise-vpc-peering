output "shared_services_vpc_id" {
  description = "ID of the Shared Services VPC."
  value       = module.shared_services_vpc.vpc_id
}

output "shared_services_private_subnet_id" {
  description = "ID of the Shared Services private subnet."
  value       = module.shared_services_vpc.private_subnet_id
}

output "patient_platform_vpc_id" {
  description = "ID of the Patient Platform VPC."
  value       = module.patient_platform_vpc.vpc_id
}

output "patient_platform_private_subnet_id" {
  description = "ID of the Patient Platform private subnet."
  value       = module.patient_platform_vpc.private_subnet_id
}

output "vpc_peering_connection_id" {
  description = "ID of the peering connection between the Shared Services and Patient Platform VPCs."
  value       = aws_vpc_peering_connection.shared_services_to_patient_platform.id
}

output "shared_services_nat_gateway_id" {
  description = "ID of the Shared Services VPC NAT Gateway."
  value       = module.shared_services_vpc.nat_gateway_id
}

output "patient_platform_nat_gateway_id" {
  description = "ID of the Patient Platform VPC NAT Gateway."
  value       = module.patient_platform_vpc.nat_gateway_id
}

output "public_web_security_group_id" {
  description = "ID of the Patient Platform public web security group."
  value       = aws_security_group.public_web.id
}

output "private_app_security_group_id" {
  description = "ID of the Patient Platform private application security group."
  value       = aws_security_group.private_app.id
}

output "management_security_group_id" {
  description = "ID of the Shared Services management security group."
  value       = aws_security_group.management.id
}

