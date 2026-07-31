# Root Terraform configuration for the CAL-002 architecture.
# Creates the Shared Services and Patient Platform VPCs by calling the reusable
# VPC module twice, defines workload security groups, establishes VPC peering,
# and adds reciprocal private-subnet routes through the peering connection.

module "shared_services_vpc" {
  source = "./modules/vpc"

  name                    = "${var.project_name}-shared-services"
  vpc_cidr                = "10.10.0.0/16"
  availability_zone       = "us-east-1a"
  public_subnet_cidr      = "10.10.1.0/24"
  private_subnet_cidr     = "10.10.11.0/24"
  enable_internet_gateway = true
  enable_nat_gateway      = true

  tags = {
    VPCPurpose = "shared-services"
  }
}

module "patient_platform_vpc" {
  source = "./modules/vpc"

  name                    = "${var.project_name}-patient-platform"
  vpc_cidr                = "10.20.0.0/16"
  availability_zone       = "us-east-1a"
  public_subnet_cidr      = "10.20.1.0/24"
  private_subnet_cidr     = "10.20.11.0/24"
  enable_internet_gateway = true
  enable_nat_gateway      = true

  tags = {
    VPCPurpose = "patient-platform"
  }
}

resource "aws_security_group" "private_app" {
  name        = "${var.project_name}-private-app-sg"
  description = "Controls traffic to private application workloads."
  vpc_id      = module.patient_platform_vpc.vpc_id

  ingress {
    description     = "Application traffic from public web workloads"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.public_web.id]
  }

  ingress {
    description     = "Approved management traffic from Shared Services"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.management.id]
  }

  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.project_name}-private-app-sg"
    Purpose = "private-application"
  }
}

# Add VPC Peering Connection between Shared Services VPC and Patient Platform VPC
resource "aws_vpc_peering_connection" "shared_services_to_patient_platform" {
  vpc_id      = module.shared_services_vpc.vpc_id
  peer_vpc_id = module.patient_platform_vpc.vpc_id

  auto_accept = true

  tags = {
    Name = "${var.project_name}-shared-services-to-patient-platform"
  }
}

# Add security group for public web workloads in the Patient Platform VPC
resource "aws_security_group" "public_web" {
  name        = "${var.project_name}-public-web-sg"
  description = "Controls inbound traffic to public web workloads."
  vpc_id      = module.patient_platform_vpc.vpc_id

  ingress {
    description = "HTTP from the internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from the internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.project_name}-public-web-sg"
    Purpose = "public-web"
  }
}

# Add security group for public web workloads in the Shared Services VPC
resource "aws_security_group" "management" {
  name        = "${var.project_name}-management-sg"
  description = "Controls access to management workloads in the Shared Services VPC."
  vpc_id      = module.shared_services_vpc.vpc_id

  ingress {
    description = "SSH from approved management sources"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.management_source_cidr]
  }

  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.project_name}-management-sg"
    Purpose = "management"
  }
}

# Add routes to allow traffic between the two VPCs
# CIDR blocks for the PRIVATE subnets of each VPC are used as the destination for the routes, and the VPC peering connection ID is specified to route traffic through the peering connection.
resource "aws_route" "shared_services_to_patient_platform" {
  route_table_id            = module.shared_services_vpc.private_route_table_id
  destination_cidr_block    = "10.20.11.0/24"
  vpc_peering_connection_id = aws_vpc_peering_connection.shared_services_to_patient_platform.id
}

resource "aws_route" "patient_platform_to_shared_services" {
  route_table_id            = module.patient_platform_vpc.private_route_table_id
  destination_cidr_block    = "10.10.11.0/24"
  vpc_peering_connection_id = aws_vpc_peering_connection.shared_services_to_patient_platform.id
}

