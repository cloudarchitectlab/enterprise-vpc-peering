resource "aws_network_acl" "private_phi" {
  vpc_id = module.patient_platform_vpc.vpc_id

  tags = {
    Name = "${var.project_name}-private-phi-nacl"
  }
}

resource "aws_network_acl_association" "private_phi" {
  network_acl_id = aws_network_acl.private_phi.id
  subnet_id      = module.patient_platform_vpc.private_subnet_id
}

# -------------------------------------------------------------------
# Inbound rules
# -------------------------------------------------------------------

resource "aws_network_acl_rule" "private_phi_inbound_application" {
  network_acl_id = aws_network_acl.private_phi.id
  rule_number    = 100
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "10.20.1.0/24"
  from_port      = 8080
  to_port        = 8080
}

resource "aws_network_acl_rule" "private_phi_inbound_management" {
  network_acl_id = aws_network_acl.private_phi.id
  rule_number    = 110
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "10.10.11.0/24"
  from_port      = 22
  to_port        = 22
}

resource "aws_network_acl_rule" "private_phi_inbound_https_return" {
  network_acl_id = aws_network_acl.private_phi.id
  rule_number    = 120
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 1024
  to_port        = 65535
}

# -------------------------------------------------------------------
# Outbound rules
# -------------------------------------------------------------------

resource "aws_network_acl_rule" "private_phi_outbound_application_return" {
  network_acl_id = aws_network_acl.private_phi.id
  rule_number    = 100
  egress         = true
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "10.20.1.0/24"
  from_port      = 1024
  to_port        = 65535
}

resource "aws_network_acl_rule" "private_phi_outbound_management_return" {
  network_acl_id = aws_network_acl.private_phi.id
  rule_number    = 110
  egress         = true
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "10.10.11.0/24"
  from_port      = 1024
  to_port        = 65535
}

resource "aws_network_acl_rule" "private_phi_outbound_https" {
  network_acl_id = aws_network_acl.private_phi.id
  rule_number    = 120
  egress         = true
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 443
  to_port        = 443
}