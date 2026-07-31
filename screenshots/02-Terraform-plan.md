Last login: Mon Jul 27 12:19:52 on ttys003
rickpond@MacBook-Air terraform % terraform show tfplan

Terraform used the selected providers to generate the following execution plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # aws_network_acl.private_phi will be created
  + resource "aws_network_acl" "private_phi" {
      + arn        = (known after apply)
      + egress     = (known after apply)
      + id         = (known after apply)
      + ingress    = (known after apply)
      + owner_id   = (known after apply)
      + region     = "us-east-1"
      + subnet_ids = (known after apply)
      + tags       = {
          + "Name" = "cal-002-enterprise-vpc-peering-private-phi-nacl"
        }
      + tags_all   = {
          + "Environment" = "lab"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "cal-002-enterprise-vpc-peering-private-phi-nacl"
          + "Project"     = "CAL-002"
        }
      + vpc_id     = (known after apply)
    }

  # aws_network_acl_association.private_phi will be created
  + resource "aws_network_acl_association" "private_phi" {
      + id             = (known after apply)
      + network_acl_id = (known after apply)
      + region         = "us-east-1"
      + subnet_id      = (known after apply)
    }

  # aws_network_acl_rule.private_phi_inbound_application will be created
  + resource "aws_network_acl_rule" "private_phi_inbound_application" {
      + cidr_block     = "10.20.1.0/24"
      + egress         = false
      + from_port      = 8080
      + id             = (known after apply)
      + network_acl_id = (known after apply)
      + protocol       = "tcp"
      + region         = "us-east-1"
      + rule_action    = "allow"
      + rule_number    = 100
      + to_port        = 8080
    }

  # aws_network_acl_rule.private_phi_inbound_https_return will be created
  + resource "aws_network_acl_rule" "private_phi_inbound_https_return" {
      + cidr_block     = "0.0.0.0/0"
      + egress         = false
      + from_port      = 1024
      + id             = (known after apply)
      + network_acl_id = (known after apply)
      + protocol       = "tcp"
      + region         = "us-east-1"
      + rule_action    = "allow"
      + rule_number    = 120
      + to_port        = 65535
    }

  # aws_network_acl_rule.private_phi_inbound_management will be created
  + resource "aws_network_acl_rule" "private_phi_inbound_management" {
      + cidr_block     = "10.10.11.0/24"
      + egress         = false
      + from_port      = 22
      + id             = (known after apply)
      + network_acl_id = (known after apply)
      + protocol       = "tcp"
      + region         = "us-east-1"
      + rule_action    = "allow"
      + rule_number    = 110
      + to_port        = 22
    }

  # aws_network_acl_rule.private_phi_outbound_application_return will be created
  + resource "aws_network_acl_rule" "private_phi_outbound_application_return" {
      + cidr_block     = "10.20.1.0/24"
      + egress         = true
      + from_port      = 1024
      + id             = (known after apply)
      + network_acl_id = (known after apply)
      + protocol       = "tcp"
      + region         = "us-east-1"
      + rule_action    = "allow"
      + rule_number    = 100
      + to_port        = 65535
    }

  # aws_network_acl_rule.private_phi_outbound_https will be created
  + resource "aws_network_acl_rule" "private_phi_outbound_https" {
      + cidr_block     = "0.0.0.0/0"
      + egress         = true
      + from_port      = 443
      + id             = (known after apply)
      + network_acl_id = (known after apply)
      + protocol       = "tcp"
      + region         = "us-east-1"
      + rule_action    = "allow"
      + rule_number    = 120
      + to_port        = 443
    }

  # aws_network_acl_rule.private_phi_outbound_management_return will be created
  + resource "aws_network_acl_rule" "private_phi_outbound_management_return" {
      + cidr_block     = "10.10.11.0/24"
      + egress         = true
      + from_port      = 1024
      + id             = (known after apply)
      + network_acl_id = (known after apply)
      + protocol       = "tcp"
      + region         = "us-east-1"
      + rule_action    = "allow"
      + rule_number    = 110
      + to_port        = 65535
    }

  # aws_route.patient_platform_to_shared_services will be created
  + resource "aws_route" "patient_platform_to_shared_services" {
      + destination_cidr_block    = "10.10.11.0/24"
      + id                        = (known after apply)
      + instance_id               = (known after apply)
      + instance_owner_id         = (known after apply)
      + network_interface_id      = (known after apply)
      + origin                    = (known after apply)
      + region                    = "us-east-1"
      + route_table_id            = (known after apply)
      + state                     = (known after apply)
      + vpc_peering_connection_id = (known after apply)
    }

  # aws_route.shared_services_to_patient_platform will be created
  + resource "aws_route" "shared_services_to_patient_platform" {
      + destination_cidr_block    = "10.20.11.0/24"
      + id                        = (known after apply)
      + instance_id               = (known after apply)
      + instance_owner_id         = (known after apply)
      + network_interface_id      = (known after apply)
      + origin                    = (known after apply)
      + region                    = "us-east-1"
      + route_table_id            = (known after apply)
      + state                     = (known after apply)
      + vpc_peering_connection_id = (known after apply)
    }

  # aws_security_group.management will be created
  + resource "aws_security_group" "management" {
      + arn                    = (known after apply)
      + description            = "Controls access to management workloads in the Shared Services VPC."
      + egress                 = [
          + {
              + cidr_blocks      = [
                  + "0.0.0.0/0",
                ]
              + description      = "Allow outbound traffic"
              + from_port        = 0
              + ipv6_cidr_blocks = []
              + prefix_list_ids  = []
              + protocol         = "-1"
              + security_groups  = []
              + self             = false
              + to_port          = 0
            },
        ]
      + id                     = (known after apply)
      + ingress                = [
          + {
              + cidr_blocks      = [
                  + "10.10.11.0/24",
                ]
              + description      = "SSH from approved management sources"
              + from_port        = 22
              + ipv6_cidr_blocks = []
              + prefix_list_ids  = []
              + protocol         = "tcp"
              + security_groups  = []
              + self             = false
              + to_port          = 22
            },
        ]
      + name                   = "cal-002-enterprise-vpc-peering-management-sg"
      + name_prefix            = (known after apply)
      + owner_id               = (known after apply)
      + region                 = "us-east-1"
      + revoke_rules_on_delete = false
      + tags                   = {
          + "Name"    = "cal-002-enterprise-vpc-peering-management-sg"
          + "Purpose" = "management"
        }
      + tags_all               = {
          + "Environment" = "lab"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "cal-002-enterprise-vpc-peering-management-sg"
          + "Project"     = "CAL-002"
          + "Purpose"     = "management"
        }
      + vpc_id                 = (known after apply)
    }

  # aws_security_group.private_app will be created
  + resource "aws_security_group" "private_app" {
      + arn                    = (known after apply)
      + description            = "Controls traffic to private application workloads."
      + egress                 = [
          + {
              + cidr_blocks      = [
                  + "0.0.0.0/0",
                ]
              + description      = "Allow outbound traffic"
              + from_port        = 0
              + ipv6_cidr_blocks = []
              + prefix_list_ids  = []
              + protocol         = "-1"
              + security_groups  = []
              + self             = false
              + to_port          = 0
            },
        ]
      + id                     = (known after apply)
      + ingress                = [
          + {
              + cidr_blocks      = []
              + description      = "Application traffic from public web workloads"
              + from_port        = 8080
              + ipv6_cidr_blocks = []
              + prefix_list_ids  = []
              + protocol         = "tcp"
              + security_groups  = (known after apply)
              + self             = false
              + to_port          = 8080
            },
          + {
              + cidr_blocks      = []
              + description      = "Approved management traffic from Shared Services"
              + from_port        = 22
              + ipv6_cidr_blocks = []
              + prefix_list_ids  = []
              + protocol         = "tcp"
              + security_groups  = (known after apply)
              + self             = false
              + to_port          = 22
            },
        ]
      + name                   = "cal-002-enterprise-vpc-peering-private-app-sg"
      + name_prefix            = (known after apply)
      + owner_id               = (known after apply)
      + region                 = "us-east-1"
      + revoke_rules_on_delete = false
      + tags                   = {
          + "Name"    = "cal-002-enterprise-vpc-peering-private-app-sg"
          + "Purpose" = "private-application"
        }
      + tags_all               = {
          + "Environment" = "lab"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "cal-002-enterprise-vpc-peering-private-app-sg"
          + "Project"     = "CAL-002"
          + "Purpose"     = "private-application"
        }
      + vpc_id                 = (known after apply)
    }

  # aws_security_group.public_web will be created
  + resource "aws_security_group" "public_web" {
      + arn                    = (known after apply)
      + description            = "Controls inbound traffic to public web workloads."
      + egress                 = [
          + {
              + cidr_blocks      = [
                  + "0.0.0.0/0",
                ]
              + description      = "Allow outbound traffic"
              + from_port        = 0
              + ipv6_cidr_blocks = []
              + prefix_list_ids  = []
              + protocol         = "-1"
              + security_groups  = []
              + self             = false
              + to_port          = 0
            },
        ]
      + id                     = (known after apply)
      + ingress                = [
          + {
              + cidr_blocks      = [
                  + "0.0.0.0/0",
                ]
              + description      = "HTTP from the internet"
              + from_port        = 80
              + ipv6_cidr_blocks = []
              + prefix_list_ids  = []
              + protocol         = "tcp"
              + security_groups  = []
              + self             = false
              + to_port          = 80
            },
          + {
              + cidr_blocks      = [
                  + "0.0.0.0/0",
                ]
              + description      = "HTTPS from the internet"
              + from_port        = 443
              + ipv6_cidr_blocks = []
              + prefix_list_ids  = []
              + protocol         = "tcp"
              + security_groups  = []
              + self             = false
              + to_port          = 443
            },
        ]
      + name                   = "cal-002-enterprise-vpc-peering-public-web-sg"
      + name_prefix            = (known after apply)
      + owner_id               = (known after apply)
      + region                 = "us-east-1"
      + revoke_rules_on_delete = false
      + tags                   = {
          + "Name"    = "cal-002-enterprise-vpc-peering-public-web-sg"
          + "Purpose" = "public-web"
        }
      + tags_all               = {
          + "Environment" = "lab"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "cal-002-enterprise-vpc-peering-public-web-sg"
          + "Project"     = "CAL-002"
          + "Purpose"     = "public-web"
        }
      + vpc_id                 = (known after apply)
    }

  # aws_vpc_peering_connection.shared_services_to_patient_platform will be created
  + resource "aws_vpc_peering_connection" "shared_services_to_patient_platform" {
      + accept_status = (known after apply)
      + auto_accept   = true
      + id            = (known after apply)
      + peer_owner_id = (known after apply)
      + peer_region   = (known after apply)
      + peer_vpc_id   = (known after apply)
      + region        = "us-east-1"
      + tags          = {
          + "Name" = "cal-002-enterprise-vpc-peering-shared-services-to-patient-platform"
        }
      + tags_all      = {
          + "Environment" = "lab"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "cal-002-enterprise-vpc-peering-shared-services-to-patient-platform"
          + "Project"     = "CAL-002"
        }
      + vpc_id        = (known after apply)

      + accepter (known after apply)

      + requester (known after apply)
    }

  # module.patient_platform_vpc.aws_eip.nat[0] will be created
  + resource "aws_eip" "nat" {
      + allocation_id        = (known after apply)
      + arn                  = (known after apply)
      + association_id       = (known after apply)
      + carrier_ip           = (known after apply)
      + customer_owned_ip    = (known after apply)
      + domain               = "vpc"
      + id                   = (known after apply)
      + instance             = (known after apply)
      + ipam_pool_id         = (known after apply)
      + network_border_group = (known after apply)
      + network_interface    = (known after apply)
      + private_dns          = (known after apply)
      + private_ip           = (known after apply)
      + ptr_record           = (known after apply)
      + public_dns           = (known after apply)
      + public_ip            = (known after apply)
      + public_ipv4_pool     = (known after apply)
      + region               = "us-east-1"
      + tags                 = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-patient-platform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-patient-platform-nat-eip"
          + "VPCPurpose"            = "patient-platform"
        }
      + tags_all             = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-patient-platform"
          + "Environment"           = "lab"
          + "ManagedBy"             = "Terraform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-patient-platform-nat-eip"
          + "Project"               = "CAL-002"
          + "VPCPurpose"            = "patient-platform"
        }
    }

  # module.patient_platform_vpc.aws_internet_gateway.this[0] will be created
  + resource "aws_internet_gateway" "this" {
      + arn      = (known after apply)
      + id       = (known after apply)
      + owner_id = (known after apply)
      + region   = "us-east-1"
      + tags     = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-patient-platform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-patient-platform-igw"
          + "VPCPurpose"            = "patient-platform"
        }
      + tags_all = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-patient-platform"
          + "Environment"           = "lab"
          + "ManagedBy"             = "Terraform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-patient-platform-igw"
          + "Project"               = "CAL-002"
          + "VPCPurpose"            = "patient-platform"
        }
      + vpc_id   = (known after apply)
    }

  # module.patient_platform_vpc.aws_nat_gateway.this[0] will be created
  + resource "aws_nat_gateway" "this" {
      + allocation_id                      = (known after apply)
      + association_id                     = (known after apply)
      + auto_provision_zones               = (known after apply)
      + auto_scaling_ips                   = (known after apply)
      + availability_mode                  = (known after apply)
      + connectivity_type                  = "public"
      + id                                 = (known after apply)
      + network_interface_id               = (known after apply)
      + private_ip                         = (known after apply)
      + public_ip                          = (known after apply)
      + region                             = "us-east-1"
      + regional_nat_gateway_address       = (known after apply)
      + regional_nat_gateway_auto_mode     = (known after apply)
      + route_table_id                     = (known after apply)
      + secondary_allocation_ids           = (known after apply)
      + secondary_private_ip_address_count = (known after apply)
      + secondary_private_ip_addresses     = (known after apply)
      + subnet_id                          = (known after apply)
      + tags                               = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-patient-platform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-patient-platform-nat-gateway"
          + "VPCPurpose"            = "patient-platform"
        }
      + tags_all                           = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-patient-platform"
          + "Environment"           = "lab"
          + "ManagedBy"             = "Terraform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-patient-platform-nat-gateway"
          + "Project"               = "CAL-002"
          + "VPCPurpose"            = "patient-platform"
        }
      + vpc_id                             = (known after apply)
    }

  # module.patient_platform_vpc.aws_route.private_internet[0] will be created
  + resource "aws_route" "private_internet" {
      + destination_cidr_block = "0.0.0.0/0"
      + id                     = (known after apply)
      + instance_id            = (known after apply)
      + instance_owner_id      = (known after apply)
      + nat_gateway_id         = (known after apply)
      + network_interface_id   = (known after apply)
      + origin                 = (known after apply)
      + region                 = "us-east-1"
      + route_table_id         = (known after apply)
      + state                  = (known after apply)
    }

  # module.patient_platform_vpc.aws_route.public_internet[0] will be created
  + resource "aws_route" "public_internet" {
      + destination_cidr_block = "0.0.0.0/0"
      + gateway_id             = (known after apply)
      + id                     = (known after apply)
      + instance_id            = (known after apply)
      + instance_owner_id      = (known after apply)
      + network_interface_id   = (known after apply)
      + origin                 = (known after apply)
      + region                 = "us-east-1"
      + route_table_id         = (known after apply)
      + state                  = (known after apply)
    }

  # module.patient_platform_vpc.aws_route_table.private will be created
  + resource "aws_route_table" "private" {
      + arn              = (known after apply)
      + id               = (known after apply)
      + owner_id         = (known after apply)
      + propagating_vgws = (known after apply)
      + region           = "us-east-1"
      + route            = (known after apply)
      + tags             = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-patient-platform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-patient-platform-private-rt"
          + "Tier"                  = "private"
          + "VPCPurpose"            = "patient-platform"
        }
      + tags_all         = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-patient-platform"
          + "Environment"           = "lab"
          + "ManagedBy"             = "Terraform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-patient-platform-private-rt"
          + "Project"               = "CAL-002"
          + "Tier"                  = "private"
          + "VPCPurpose"            = "patient-platform"
        }
      + vpc_id           = (known after apply)
    }

  # module.patient_platform_vpc.aws_route_table.public will be created
  + resource "aws_route_table" "public" {
      + arn              = (known after apply)
      + id               = (known after apply)
      + owner_id         = (known after apply)
      + propagating_vgws = (known after apply)
      + region           = "us-east-1"
      + route            = (known after apply)
      + tags             = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-patient-platform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-patient-platform-public-rt"
          + "Tier"                  = "public"
          + "VPCPurpose"            = "patient-platform"
        }
      + tags_all         = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-patient-platform"
          + "Environment"           = "lab"
          + "ManagedBy"             = "Terraform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-patient-platform-public-rt"
          + "Project"               = "CAL-002"
          + "Tier"                  = "public"
          + "VPCPurpose"            = "patient-platform"
        }
      + vpc_id           = (known after apply)
    }

  # module.patient_platform_vpc.aws_route_table_association.private will be created
  + resource "aws_route_table_association" "private" {
      + id             = (known after apply)
      + region         = "us-east-1"
      + route_table_id = (known after apply)
      + subnet_id      = (known after apply)
    }

  # module.patient_platform_vpc.aws_route_table_association.public will be created
  + resource "aws_route_table_association" "public" {
      + id             = (known after apply)
      + region         = "us-east-1"
      + route_table_id = (known after apply)
      + subnet_id      = (known after apply)
    }

  # module.patient_platform_vpc.aws_subnet.private will be created
  + resource "aws_subnet" "private" {
      + arn                                            = (known after apply)
      + assign_ipv6_address_on_creation                = false
      + availability_zone                              = "us-east-1a"
      + availability_zone_id                           = (known after apply)
      + cidr_block                                     = "10.20.11.0/24"
      + enable_dns64                                   = false
      + enable_resource_name_dns_a_record_on_launch    = false
      + enable_resource_name_dns_aaaa_record_on_launch = false
      + id                                             = (known after apply)
      + ipv6_cidr_block                                = (known after apply)
      + ipv6_cidr_block_association_id                 = (known after apply)
      + ipv6_native                                    = false
      + map_public_ip_on_launch                        = false
      + owner_id                                       = (known after apply)
      + private_dns_hostname_type_on_launch            = (known after apply)
      + region                                         = "us-east-1"
      + tags                                           = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-patient-platform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-patient-platform-private-subnet"
          + "Tier"                  = "private"
          + "VPCPurpose"            = "patient-platform"
        }
      + tags_all                                       = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-patient-platform"
          + "Environment"           = "lab"
          + "ManagedBy"             = "Terraform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-patient-platform-private-subnet"
          + "Project"               = "CAL-002"
          + "Tier"                  = "private"
          + "VPCPurpose"            = "patient-platform"
        }
      + vpc_id                                         = (known after apply)
    }

  # module.patient_platform_vpc.aws_subnet.public will be created
  + resource "aws_subnet" "public" {
      + arn                                            = (known after apply)
      + assign_ipv6_address_on_creation                = false
      + availability_zone                              = "us-east-1a"
      + availability_zone_id                           = (known after apply)
      + cidr_block                                     = "10.20.1.0/24"
      + enable_dns64                                   = false
      + enable_resource_name_dns_a_record_on_launch    = false
      + enable_resource_name_dns_aaaa_record_on_launch = false
      + id                                             = (known after apply)
      + ipv6_cidr_block                                = (known after apply)
      + ipv6_cidr_block_association_id                 = (known after apply)
      + ipv6_native                                    = false
      + map_public_ip_on_launch                        = true
      + owner_id                                       = (known after apply)
      + private_dns_hostname_type_on_launch            = (known after apply)
      + region                                         = "us-east-1"
      + tags                                           = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-patient-platform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-patient-platform-public-subnet"
          + "Tier"                  = "public"
          + "VPCPurpose"            = "patient-platform"
        }
      + tags_all                                       = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-patient-platform"
          + "Environment"           = "lab"
          + "ManagedBy"             = "Terraform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-patient-platform-public-subnet"
          + "Project"               = "CAL-002"
          + "Tier"                  = "public"
          + "VPCPurpose"            = "patient-platform"
        }
      + vpc_id                                         = (known after apply)
    }

  # module.patient_platform_vpc.aws_vpc.this will be created
  + resource "aws_vpc" "this" {
      + arn                                  = (known after apply)
      + cidr_block                           = "10.20.0.0/16"
      + default_network_acl_id               = (known after apply)
      + default_route_table_id               = (known after apply)
      + default_security_group_id            = (known after apply)
      + dhcp_options_id                      = (known after apply)
      + enable_dns_hostnames                 = true
      + enable_dns_support                   = true
      + enable_network_address_usage_metrics = (known after apply)
      + id                                   = (known after apply)
      + instance_tenancy                     = "default"
      + ipv6_association_id                  = (known after apply)
      + ipv6_cidr_block                      = (known after apply)
      + ipv6_cidr_block_network_border_group = (known after apply)
      + main_route_table_id                  = (known after apply)
      + owner_id                             = (known after apply)
      + region                               = "us-east-1"
      + tags                                 = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-patient-platform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-patient-platform-vpc"
          + "VPCPurpose"            = "patient-platform"
        }
      + tags_all                             = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-patient-platform"
          + "Environment"           = "lab"
          + "ManagedBy"             = "Terraform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-patient-platform-vpc"
          + "Project"               = "CAL-002"
          + "VPCPurpose"            = "patient-platform"
        }
    }

  # module.shared_services_vpc.aws_eip.nat[0] will be created
  + resource "aws_eip" "nat" {
      + allocation_id        = (known after apply)
      + arn                  = (known after apply)
      + association_id       = (known after apply)
      + carrier_ip           = (known after apply)
      + customer_owned_ip    = (known after apply)
      + domain               = "vpc"
      + id                   = (known after apply)
      + instance             = (known after apply)
      + ipam_pool_id         = (known after apply)
      + network_border_group = (known after apply)
      + network_interface    = (known after apply)
      + private_dns          = (known after apply)
      + private_ip           = (known after apply)
      + ptr_record           = (known after apply)
      + public_dns           = (known after apply)
      + public_ip            = (known after apply)
      + public_ipv4_pool     = (known after apply)
      + region               = "us-east-1"
      + tags                 = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-shared-services"
          + "Name"                  = "cal-002-enterprise-vpc-peering-shared-services-nat-eip"
          + "VPCPurpose"            = "shared-services"
        }
      + tags_all             = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-shared-services"
          + "Environment"           = "lab"
          + "ManagedBy"             = "Terraform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-shared-services-nat-eip"
          + "Project"               = "CAL-002"
          + "VPCPurpose"            = "shared-services"
        }
    }

  # module.shared_services_vpc.aws_internet_gateway.this[0] will be created
  + resource "aws_internet_gateway" "this" {
      + arn      = (known after apply)
      + id       = (known after apply)
      + owner_id = (known after apply)
      + region   = "us-east-1"
      + tags     = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-shared-services"
          + "Name"                  = "cal-002-enterprise-vpc-peering-shared-services-igw"
          + "VPCPurpose"            = "shared-services"
        }
      + tags_all = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-shared-services"
          + "Environment"           = "lab"
          + "ManagedBy"             = "Terraform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-shared-services-igw"
          + "Project"               = "CAL-002"
          + "VPCPurpose"            = "shared-services"
        }
      + vpc_id   = (known after apply)
    }

  # module.shared_services_vpc.aws_nat_gateway.this[0] will be created
  + resource "aws_nat_gateway" "this" {
      + allocation_id                      = (known after apply)
      + association_id                     = (known after apply)
      + auto_provision_zones               = (known after apply)
      + auto_scaling_ips                   = (known after apply)
      + availability_mode                  = (known after apply)
      + connectivity_type                  = "public"
      + id                                 = (known after apply)
      + network_interface_id               = (known after apply)
      + private_ip                         = (known after apply)
      + public_ip                          = (known after apply)
      + region                             = "us-east-1"
      + regional_nat_gateway_address       = (known after apply)
      + regional_nat_gateway_auto_mode     = (known after apply)
      + route_table_id                     = (known after apply)
      + secondary_allocation_ids           = (known after apply)
      + secondary_private_ip_address_count = (known after apply)
      + secondary_private_ip_addresses     = (known after apply)
      + subnet_id                          = (known after apply)
      + tags                               = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-shared-services"
          + "Name"                  = "cal-002-enterprise-vpc-peering-shared-services-nat-gateway"
          + "VPCPurpose"            = "shared-services"
        }
      + tags_all                           = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-shared-services"
          + "Environment"           = "lab"
          + "ManagedBy"             = "Terraform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-shared-services-nat-gateway"
          + "Project"               = "CAL-002"
          + "VPCPurpose"            = "shared-services"
        }
      + vpc_id                             = (known after apply)
    }

  # module.shared_services_vpc.aws_route.private_internet[0] will be created
  + resource "aws_route" "private_internet" {
      + destination_cidr_block = "0.0.0.0/0"
      + id                     = (known after apply)
      + instance_id            = (known after apply)
      + instance_owner_id      = (known after apply)
      + nat_gateway_id         = (known after apply)
      + network_interface_id   = (known after apply)
      + origin                 = (known after apply)
      + region                 = "us-east-1"
      + route_table_id         = (known after apply)
      + state                  = (known after apply)
    }

  # module.shared_services_vpc.aws_route.public_internet[0] will be created
  + resource "aws_route" "public_internet" {
      + destination_cidr_block = "0.0.0.0/0"
      + gateway_id             = (known after apply)
      + id                     = (known after apply)
      + instance_id            = (known after apply)
      + instance_owner_id      = (known after apply)
      + network_interface_id   = (known after apply)
      + origin                 = (known after apply)
      + region                 = "us-east-1"
      + route_table_id         = (known after apply)
      + state                  = (known after apply)
    }

  # module.shared_services_vpc.aws_route_table.private will be created
  + resource "aws_route_table" "private" {
      + arn              = (known after apply)
      + id               = (known after apply)
      + owner_id         = (known after apply)
      + propagating_vgws = (known after apply)
      + region           = "us-east-1"
      + route            = (known after apply)
      + tags             = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-shared-services"
          + "Name"                  = "cal-002-enterprise-vpc-peering-shared-services-private-rt"
          + "Tier"                  = "private"
          + "VPCPurpose"            = "shared-services"
        }
      + tags_all         = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-shared-services"
          + "Environment"           = "lab"
          + "ManagedBy"             = "Terraform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-shared-services-private-rt"
          + "Project"               = "CAL-002"
          + "Tier"                  = "private"
          + "VPCPurpose"            = "shared-services"
        }
      + vpc_id           = (known after apply)
    }

  # module.shared_services_vpc.aws_route_table.public will be created
  + resource "aws_route_table" "public" {
      + arn              = (known after apply)
      + id               = (known after apply)
      + owner_id         = (known after apply)
      + propagating_vgws = (known after apply)
      + region           = "us-east-1"
      + route            = (known after apply)
      + tags             = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-shared-services"
          + "Name"                  = "cal-002-enterprise-vpc-peering-shared-services-public-rt"
          + "Tier"                  = "public"
          + "VPCPurpose"            = "shared-services"
        }
      + tags_all         = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-shared-services"
          + "Environment"           = "lab"
          + "ManagedBy"             = "Terraform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-shared-services-public-rt"
          + "Project"               = "CAL-002"
          + "Tier"                  = "public"
          + "VPCPurpose"            = "shared-services"
        }
      + vpc_id           = (known after apply)
    }

  # module.shared_services_vpc.aws_route_table_association.private will be created
  + resource "aws_route_table_association" "private" {
      + id             = (known after apply)
      + region         = "us-east-1"
      + route_table_id = (known after apply)
      + subnet_id      = (known after apply)
    }

  # module.shared_services_vpc.aws_route_table_association.public will be created
  + resource "aws_route_table_association" "public" {
      + id             = (known after apply)
      + region         = "us-east-1"
      + route_table_id = (known after apply)
      + subnet_id      = (known after apply)
    }

  # module.shared_services_vpc.aws_subnet.private will be created
  + resource "aws_subnet" "private" {
      + arn                                            = (known after apply)
      + assign_ipv6_address_on_creation                = false
      + availability_zone                              = "us-east-1a"
      + availability_zone_id                           = (known after apply)
      + cidr_block                                     = "10.10.11.0/24"
      + enable_dns64                                   = false
      + enable_resource_name_dns_a_record_on_launch    = false
      + enable_resource_name_dns_aaaa_record_on_launch = false
      + id                                             = (known after apply)
      + ipv6_cidr_block                                = (known after apply)
      + ipv6_cidr_block_association_id                 = (known after apply)
      + ipv6_native                                    = false
      + map_public_ip_on_launch                        = false
      + owner_id                                       = (known after apply)
      + private_dns_hostname_type_on_launch            = (known after apply)
      + region                                         = "us-east-1"
      + tags                                           = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-shared-services"
          + "Name"                  = "cal-002-enterprise-vpc-peering-shared-services-private-subnet"
          + "Tier"                  = "private"
          + "VPCPurpose"            = "shared-services"
        }
      + tags_all                                       = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-shared-services"
          + "Environment"           = "lab"
          + "ManagedBy"             = "Terraform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-shared-services-private-subnet"
          + "Project"               = "CAL-002"
          + "Tier"                  = "private"
          + "VPCPurpose"            = "shared-services"
        }
      + vpc_id                                         = (known after apply)
    }

  # module.shared_services_vpc.aws_subnet.public will be created
  + resource "aws_subnet" "public" {
      + arn                                            = (known after apply)
      + assign_ipv6_address_on_creation                = false
      + availability_zone                              = "us-east-1a"
      + availability_zone_id                           = (known after apply)
      + cidr_block                                     = "10.10.1.0/24"
      + enable_dns64                                   = false
      + enable_resource_name_dns_a_record_on_launch    = false
      + enable_resource_name_dns_aaaa_record_on_launch = false
      + id                                             = (known after apply)
      + ipv6_cidr_block                                = (known after apply)
      + ipv6_cidr_block_association_id                 = (known after apply)
      + ipv6_native                                    = false
      + map_public_ip_on_launch                        = true
      + owner_id                                       = (known after apply)
      + private_dns_hostname_type_on_launch            = (known after apply)
      + region                                         = "us-east-1"
      + tags                                           = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-shared-services"
          + "Name"                  = "cal-002-enterprise-vpc-peering-shared-services-public-subnet"
          + "Tier"                  = "public"
          + "VPCPurpose"            = "shared-services"
        }
      + tags_all                                       = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-shared-services"
          + "Environment"           = "lab"
          + "ManagedBy"             = "Terraform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-shared-services-public-subnet"
          + "Project"               = "CAL-002"
          + "Tier"                  = "public"
          + "VPCPurpose"            = "shared-services"
        }
      + vpc_id                                         = (known after apply)
    }

  # module.shared_services_vpc.aws_vpc.this will be created
  + resource "aws_vpc" "this" {
      + arn                                  = (known after apply)
      + cidr_block                           = "10.10.0.0/16"
      + default_network_acl_id               = (known after apply)
      + default_route_table_id               = (known after apply)
      + default_security_group_id            = (known after apply)
      + dhcp_options_id                      = (known after apply)
      + enable_dns_hostnames                 = true
      + enable_dns_support                   = true
      + enable_network_address_usage_metrics = (known after apply)
      + id                                   = (known after apply)
      + instance_tenancy                     = "default"
      + ipv6_association_id                  = (known after apply)
      + ipv6_cidr_block                      = (known after apply)
      + ipv6_cidr_block_network_border_group = (known after apply)
      + main_route_table_id                  = (known after apply)
      + owner_id                             = (known after apply)
      + region                               = "us-east-1"
      + tags                                 = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-shared-services"
          + "Name"                  = "cal-002-enterprise-vpc-peering-shared-services-vpc"
          + "VPCPurpose"            = "shared-services"
        }
      + tags_all                             = {
          + "ArchitectureComponent" = "cal-002-enterprise-vpc-peering-shared-services"
          + "Environment"           = "lab"
          + "ManagedBy"             = "Terraform"
          + "Name"                  = "cal-002-enterprise-vpc-peering-shared-services-vpc"
          + "Project"               = "CAL-002"
          + "VPCPurpose"            = "shared-services"
        }
    }

Plan: 38 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + management_security_group_id       = (known after apply)
  + patient_platform_nat_gateway_id    = (known after apply)
  + patient_platform_private_subnet_id = (known after apply)
  + patient_platform_vpc_id            = (known after apply)
  + private_app_security_group_id      = (known after apply)
  + public_web_security_group_id       = (known after apply)
  + shared_services_nat_gateway_id     = (known after apply)
  + shared_services_private_subnet_id  = (known after apply)
  + shared_services_vpc_id             = (known after apply)
  + vpc_peering_connection_id          = (known after apply)
rickpond@MacBook-Air terraform % 
