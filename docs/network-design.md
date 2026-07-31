# Network Design

## Purpose

This document defines the logical network design for CAL-002, an enterprise VPC peering case study that separates shared operational services from a patient-facing application environment processing protected health information.

This document owns network topology, CIDR planning, subnet placement, Availability Zone placement, route tables, Internet Gateways, NAT Gateways, VPC peering, DNS considerations, and approved network paths.

Security intent, trust boundaries, threats, control policy, encryption, monitoring, risks, and deferred protections are maintained in `security-design.md`.

Test procedures, expected results, actual results, evidence, exceptions, and AWS Well-Architected Framework findings are maintained in `validation.md`.

CAL-002 builds directly upon the networking foundation established in CAL-001, AWS Networking Foundations.

The design reuses the foundational VPC pattern and extends it into a two-VPC architecture with:

- Purpose-specific VPCs
- Public and private subnet separation
- Independent internet egress
- VPC peering
- Cross-VPC management access
- Explicit routing
- Layered network security
- Protected workload placement
- Architecture as Code
- Future Terraform module reuse

This document describes the approved logical network design.

Detailed Terraform resource definitions will be added during the implementation phase.

---

## Design Objectives

The network design must:

- Separate shared operational services from patient application workloads.
- Prevent direct internet access to private resources.
- Permit approved public application traffic through a controlled entry point.
- Permit controlled outbound access for patches, updates, package repositories, and approved external services.
- Permit approved private management traffic between VPCs.
- Restrict cross-VPC communication to explicitly routed and authorized traffic.
- Preserve clear trust boundaries.
- Apply layered network controls.
- Reuse the foundational networking pattern established in CAL-001.
- Support future multi-AZ, multi-account, and centralized networking designs.
- Remain understandable without requiring readers to inspect Terraform code.

---

## Relationship to CAL-001

CAL-001 established the foundational AWS VPC pattern used by this design.

That foundation included:

- Custom VPC addressing
- Public and private subnet separation
- Availability Zone-aware subnet placement
- Internet Gateway connectivity
- Public and private route tables
- NAT Gateway-based private workload egress
- Security Group separation by function
- Explicit routing
- Infrastructure as Code
- Architecture as Code
- Validation of deployed resources against documented intent

CAL-002 applies that foundational pattern twice:

- Shared Services VPC
- Patient Platform VPC

CAL-002 then extends the foundation with:

- VPC peering
- Cross-VPC routing
- Shared management services
- Centralized logging and monitoring concepts
- PHI workload isolation
- Independent outbound egress for each VPC
- Explicit private management paths
- Additional subnet-level and resource-level controls

The intent is not to recreate CAL-001 independently.

CAL-002 demonstrates how a validated foundational architecture can become a reusable building block for a more complex enterprise system.

That reuse is demonstrated through:

- Refactoring the CAL-001 VPC pattern into a reusable local Terraform module.
- Instantiating the module once for the Shared Services VPC and once for the Patient Platform VPC.
- Keeping generic VPC construction inside the module.
- Keeping CAL-002-specific peering, security, and workload policy in the root configuration.
- Documenting the architectural lineage in the module README and architecture decisions.
- Validating both module instances against the approved design.

A module-level Terraform comment may identify the CAL-001 architectural lineage, but individual resources should not be labeled as copied code because refactoring will make that claim difficult to maintain.

| CAL-001 Foundation | CAL-002 Evolution |
|---|---|
| One custom VPC | Two purpose-specific VPCs |
| Public and private subnet pattern | Foundational pattern instantiated twice |
| Internet egress pattern | Independent egress for each VPC |
| Explicit routing | Explicit cross-VPC peering routes |
| Security Group separation | Purpose-specific trust and security boundaries |
| Single case-study configuration | Reusable Terraform module |

---

## Diagram Responsibilities

CAL-002 maintains separate diagrams for different levels of architectural abstraction.

### Conceptual Architecture

Source:

```text
diagrams/source/conceptual-architecture.mmd
```

Exported artifact:

```text
diagrams/exported/conceptual-architecture.svg
```

The conceptual architecture identifies:

- The Shared Services VPC
- The Patient Platform VPC
- The primary responsibility of each environment
- The major service categories
- The private relationship established through VPC peering

It intentionally excludes:

- CIDR blocks
- Availability Zones
- Subnets
- Route tables
- Internet Gateways
- NAT Gateways
- Elastic IP addresses
- Network ACLs
- Security Groups
- Detailed traffic paths
- Terraform resource names

The conceptual architecture answers:

> What are the major environments, what responsibilities do they have, and how are they related?

### Architecture Overview

Source:

```text
diagrams/source/architecture-overview.mmd
```

Exported artifact:

```text
diagrams/exported/architecture-overview.svg
```

The architecture overview represents:

- VPC CIDR allocation
- Availability Zone placement
- Public and private subnet tiers
- Internet Gateways
- NAT Gateways
- Elastic IP associations
- Public and private route tables
- VPC peering routes
- Network ACL boundaries
- Security Group boundaries
- Workload placement
- Public application ingress
- Private management traffic
- Controlled outbound patching and update paths

The architecture overview answers:

> How are the network boundaries, workloads, routes, security controls, and approved traffic paths organized?

Traffic arrows communicate approved architectural paths.

Route tables are represented through subnet associations and route targets rather than as physical devices positioned inline with packet flow.

---

## Regional Design

The current architecture is designed for:

```text
AWS Region: us-east-1
```

Both VPCs are located in the same AWS Region.

The current design remains single-region to keep the case study focused on:

- Foundational reuse
- VPC separation
- VPC peering
- Routing
- Security boundaries
- Controlled ingress
- Controlled egress
- Private management traffic

The design can later evolve to support:

- Multiple AWS Regions
- Multiple AWS accounts
- Cross-account VPC peering
- Cross-region VPC peering
- Transit Gateway
- Centralized network services
- Centralized egress inspection
- Hybrid connectivity

---

## VPC Addressing Plan

The architecture uses non-overlapping RFC 1918 address space.

| VPC | CIDR | Purpose |
|---|---:|---|
| Shared Services VPC | `10.10.0.0/16` | Management, logging, monitoring, DNS, and shared operational services |
| Patient Platform VPC | `10.20.0.0/16` | Public application entry point and private PHI-processing workloads |

Non-overlapping address ranges are required for VPC peering.

The second octet identifies the VPC:

```text
10.10.0.0/16 — Shared Services
10.20.0.0/16 — Patient Platform
```

The third octet identifies the initial subnet tier:

```text
.1.0/24  — Public subnet
.11.0/24 — Private subnet
```

This convention improves readability and reserves address space for future subnet and Availability Zone expansion.

---

## Subnet Addressing Plan

| VPC | Availability Zone | Subnet | CIDR | Classification |
|---|---|---|---:|---|
| Shared Services | `us-east-1b` | Shared Services Public Subnet | `10.10.1.0/24` | Public |
| Shared Services | `us-east-1b` | Shared Services Private Subnet | `10.10.11.0/24` | Private |
| Patient Platform | `us-east-1a` | Patient Platform Public Subnet | `10.20.1.0/24` | Public |
| Patient Platform | `us-east-1a` | Private PHI Subnet | `10.20.11.0/24` | Private |

The current design uses one Availability Zone per VPC for conceptual and implementation clarity.

This is not the final high-availability design.

A later phase may add public and private subnets across multiple Availability Zones.

---

# Shared Services VPC

## Purpose

The Shared Services VPC hosts operational capabilities used to administer, observe, and support the Patient Platform environment.

Conceptual capabilities include:

- DNS services
- Centralized logging
- Monitoring services
- Management services

These capabilities run on private management compute instances.

The Shared Services VPC does not provide public application services.

---

## Shared Services Public Subnet

```text
CIDR: 10.10.1.0/24
Availability Zone: us-east-1b
```

The Shared Services public subnet exists to support controlled internet egress from private Shared Services resources.

It contains:

- Shared Services NAT Gateway
- Elastic IP associated with the NAT Gateway

It does not contain:

- Public application workloads
- Public management endpoints
- Public SSH endpoints
- Public RDP endpoints
- Internet-facing Shared Services applications

The subnet is classified as public because its associated route table contains a default route to the Shared Services Internet Gateway.

A resource being located in a public subnet does not automatically make it publicly accessible.

---

## Shared Services Private Subnet

```text
CIDR: 10.10.11.0/24
Availability Zone: us-east-1b
```

The Shared Services private subnet contains:

- Management compute instances
- DNS services
- Centralized logging
- Monitoring services
- Management services

These services are modeled as running on the management compute instances.

Resources in this subnet:

- Do not receive public IP addresses.
- Do not have a direct route to an Internet Gateway.
- Use the Shared Services NAT Gateway for approved outbound internet access.
- Use VPC peering for approved access to the Patient Platform private subnet.
- Are protected by subnet-level and resource-level security controls.

---

## Shared Services Internet Gateway

The Shared Services Internet Gateway provides connectivity between the Shared Services public subnet and the internet.

The Internet Gateway:

- Is attached to the Shared Services VPC.
- Is the default route target for the Shared Services public route table.
- Provides the internet path used by the Shared Services NAT Gateway.
- Does not provide direct internet connectivity to the Shared Services private subnet.
- Does not provide public access to management compute.

---

## Shared Services NAT Gateway

The Shared Services NAT Gateway is deployed in the Shared Services public subnet.

It provides outbound internet connectivity for private Shared Services resources that require:

- Operating system patches
- Software updates
- Approved package repositories
- Approved external services
- Other explicitly authorized outbound dependencies

The NAT Gateway:

- Uses a dedicated Elastic IP address.
- Has a path to the Internet Gateway through the public route table.
- Does not accept unsolicited inbound internet connections.
- Is not an inbound application endpoint.
- Is not shared with the Patient Platform VPC.

All approved Shared Services workloads use this outbound path.

This includes the management compute instances hosting:

- DNS services
- Centralized logging
- Monitoring services
- Management services

The Shared Services VPC maintains independent egress because VPC peering does not provide transitive access to another VPC’s NAT Gateway or Internet Gateway.

---

## Shared Services Route Tables

### Shared Services Public Route Table

Associated subnet:

```text
10.10.1.0/24
```

Routes:

| Destination | Target | Purpose |
|---|---|---|
| `10.10.0.0/16` | Local | Intra-VPC communication |
| `0.0.0.0/0` | Shared Services Internet Gateway | Internet path for the NAT Gateway |

### Shared Services Private Route Table

Associated subnet:

```text
10.10.11.0/24
```

Routes:

| Destination | Target | Purpose |
|---|---|---|
| `10.10.0.0/16` | Local | Intra-VPC communication |
| `10.20.11.0/24` | VPC Peering Connection | Approved Patient Platform private-subnet access |
| `0.0.0.0/0` | Shared Services NAT Gateway | Approved outbound internet access |

The Shared Services private route table contains no direct route to the Internet Gateway.

---

## Shared Services Outbound Update Flow

Approved Shared Services patching and update traffic follows this architectural path:

```text
Management Compute Instance(s)
Hosting Shared Services
→ Shared Services private subnet controls
→ Shared Services private route
→ Shared Services NAT Gateway
→ Shared Services public route
→ Shared Services Internet Gateway
→ Approved internet destination
```

This flow applies to approved outbound requirements for:

- DNS services
- Logging services
- Monitoring services
- Management services
- Operating system updates
- Software package updates
- Approved external service integrations

Return traffic follows the established connection back through the NAT Gateway.

The internet cannot initiate a new connection directly to a private Shared Services resource.

---

# Patient Platform VPC

## Purpose

The Patient Platform VPC hosts the application components that receive approved public traffic and process or store protected health information.

It contains:

- A controlled public web endpoint 
- A NAT Gateway for private workload egress
- Private PHI application compute
- Public and private route tables
- Separate subnet-level and resource-level security controls

---

## Patient Platform Public Subnet

```text
CIDR: 10.20.1.0/24
Availability Zone: us-east-1a
```

The Patient Platform public subnet contains:

- Public Web Endpoint
- Patient Platform NAT Gateway
- Elastic IP associated with the NAT Gateway

The public subnet provides two distinct functions:

1. Approved public application ingress
2. Outbound internet access for private workloads through the NAT Gateway

The public subnet does not contain PHI application compute.

---

## Public Web Endpoint

The Patient Platform public subnet contains a controlled Public Web Endpoint.

The endpoint represents the stable architectural requirement for receiving approved public application traffic.

The specific AWS service used to implement the endpoint has not yet been selected. 

The endpoint must support:

- Approved HTTPS application traffic
- HTTP-to-HTTPS redirection where applicable
- Controlled forwarding to private application workloads
- No direct public access to private PHI compute
- Required logging and monitoring
- Required security integrations
- The approved availability model
- The approved scaling model

Potential implementation services may include:

- Application Load Balancer
- Network Load Balancer
- API Gateway
- CloudFront with an approved origin
- Another approved AWS-native application-delivery service

The implementation decision will be made after the application protocol, availability, security, scaling, and traffic-management requirements are finalized.

Direct public access to private PHI application instances is not an approved implementation pattern.

---

## Private PHI Subnet

```text
CIDR: 10.20.11.0/24
Availability Zone: us-east-1a
```

The Private PHI Subnet contains application compute that processes or stores protected health information.

Current conceptual workloads include:

- PHI Application EC2 1
- PHI Application EC2 2

These resources:

- Do not receive public IP addresses.
- Do not have a direct route to the Internet Gateway.
- Receive approved application traffic from the Public Web Endpoint path.
- Receive approved management traffic from the Shared Services VPC.
- Use the Patient Platform NAT Gateway for approved outbound access.
- Are protected by private-subnet NACL policy.
- Are protected by workload-specific Security Groups.

---

## Patient Platform Internet Gateway

The Patient Platform Internet Gateway:

- Is attached to the Patient Platform VPC.
- Supports approved public application ingress.
- Provides the public path for the Patient Platform NAT Gateway.
- Is the default route target for the Patient Platform public route table.
- Is not the default route target for the Private PHI Subnet.
- Does not provide direct public access to private PHI workloads.

---

## Patient Platform NAT Gateway

The Patient Platform NAT Gateway is deployed in the Patient Platform public subnet.

It provides approved outbound connectivity for private PHI workloads requiring:

- Operating system patches
- Software updates
- Approved package repositories
- Approved external services
- Required response traffic for established outbound sessions

The NAT Gateway:

- Uses a dedicated Elastic IP address.
- Has a path to the Patient Platform Internet Gateway.
- Is not an inbound application endpoint.
- Does not accept unsolicited inbound internet sessions.
- Is not shared with the Shared Services VPC.

---

## Patient Platform Route Tables

### Patient Platform Public Route Table

Associated subnet:

```text
10.20.1.0/24
```

Routes:

| Destination | Target | Purpose |
|---|---|---|
| `10.20.0.0/16` | Local | Intra-VPC communication |
| `0.0.0.0/0` | Patient Platform Internet Gateway | Public application ingress and NAT Gateway egress |

### Patient Platform Private Route Table

Associated subnet:

```text
10.20.11.0/24
```

Routes:

| Destination | Target | Purpose |
|---|---|---|
| `10.20.0.0/16` | Local | Intra-VPC communication |
| `10.10.11.0/24` | VPC Peering Connection | Approved Shared Services access |
| `0.0.0.0/0` | Patient Platform NAT Gateway | Approved outbound internet access |

The Patient Platform private route table contains no direct route to the Internet Gateway.

---

# VPC Peering Design

## Purpose

The VPC peering connection provides private IP connectivity between:

- Shared Services VPC
- Patient Platform VPC

The peering connection supports approved management and operational traffic without sending that traffic across the public internet.

---

## Routed Networks

The current design routes only the private subnet CIDRs required for the approved use case.

Shared Services route:

```text
10.20.11.0/24 → VPC Peering Connection
```

Patient Platform route:

```text
10.10.11.0/24 → VPC Peering Connection
```

The design intentionally avoids automatically routing the full remote VPC CIDR where narrower subnet routes are sufficient.

This communicates the intended scope of connectivity and reduces unnecessary network reachability.

---

## Peering Traffic Purpose

The primary approved peering path is:

```text
Management Compute Instance(s)
→ VPC Peering Connection
→ Private PHI Application Workloads
```

Management services run on the Shared Services management compute instances.

The architecture does not model Management Services as a separate independent network source.

The compute instances are the network-attached resources from which approved management sessions originate.

---

## Peering Limitations

VPC peering is non-transitive.

The peering connection does not allow either VPC to use:

- The other VPC’s Internet Gateway
- The other VPC’s NAT Gateway
- A third VPC reached through the peer
- A VPN path attached only to the peer
- A Direct Connect path attached only to the peer
- Other edge services through transitive routing

Each VPC therefore maintains its own:

- Internet Gateway
- Public subnet
- NAT Gateway
- Elastic IP
- Public route table
- Private default route

A future architecture may replace this pattern with Transit Gateway or another centralized network design if the number of VPCs and shared services increases.

---

# Security Control Placement

This section explains where network security controls apply so the topology and approved paths remain understandable. Detailed security policy, threats, identity, encryption, monitoring, risks, and deferred controls are maintained in `security-design.md`.

## Security Model

The network design uses layered controls:

1. Route tables determine whether a network path exists.
2. Network ACLs provide subnet-level stateless filtering.
3. Security Groups provide stateful resource-level filtering.
4. Workload and application controls govern identity, authorization, encryption, and business-level access.

No individual control is treated as the complete security boundary.

---

## Network ACLs

Network ACLs are associated with subnets.

The architecture overview places each NACL inside its associated subnet boundary to communicate its scope.

NACL policy intent includes:

- Allow only required traffic.
- Permit required ephemeral response traffic.
- Deny public SSH and RDP.
- Prevent internet-sourced traffic from reaching private subnets.
- Permit approved management paths.
- Permit approved application paths.
- Permit approved update and service traffic.

Exact rule numbers, protocols, port ranges, directionality, and ephemeral port handling will be defined during Terraform implementation.

---

## Shared Services Public Subnet NACL

Policy intent:

- No public application ingress
- No public management ingress
- No public SSH
- No public RDP
- Allow traffic required by the NAT Gateway
- Allow required response traffic
- Allow approved outbound internet traffic

---

## Shared Services Private Subnet NACL

Policy intent:

- Allow approved management-related traffic.
- Allow approved Patient Platform traffic.
- Allow required response traffic.
- Allow approved outbound update and service traffic.
- Deny unsolicited internet-sourced inbound traffic.

---

## Patient Platform Public Subnet NACL

Policy intent:

- Allow approved HTTP and HTTPS traffic.
- Allow required response traffic.
- Deny public SSH.
- Deny public RDP.
- Allow traffic required by the Patient Platform NAT Gateway.
- Allow approved communication toward private application workloads.

---

## Private PHI Subnet NACL

Policy intent:

- Allow approved application traffic from the public application tier.
- Allow approved management traffic from Shared Services.
- Allow required response traffic.
- Allow approved outbound update and service traffic.
- Deny internet-sourced inbound traffic.
- Deny unnecessary cross-VPC traffic.

---

## Security Groups

### Management Security Group

The Management Security Group protects Shared Services management compute.

Inbound intent:

- Approved management sources only
- Authorized management ports only
- No public administrative access

Outbound intent:

- Approved Patient Platform destinations
- Approved management protocols
- Approved update destinations
- Approved service destinations

### Public Ingress Security Group

The Public Ingress Security Group protects the Public Web Endpoint.

Inbound intent:

- TCP 443 from approved public sources
- TCP 80 only when required for HTTPS redirection
- No SSH
- No RDP

Outbound intent:

- Approved private application destinations only
- Approved application ports only

### Private Workload Security Group

The Private Workload Security Group protects private PHI application compute.

Inbound intent:

- Approved application traffic from the public application tier
- Approved management traffic from the Shared Services environment
- No direct internet-sourced traffic

Outbound intent:

- Required destinations only
- Approved patching and update services
- Approved application dependencies
- Required response traffic

Where cross-VPC Security Group references are not supported or appropriate for the final deployment model, approved source CIDRs will be used and documented.

---

# Approved Traffic Flows

## Public Application Ingress

The approved public application path is:

```text
Internet
→ Patient Platform Internet Gateway
→ Patient Platform public subnet controls
→ Public Ingress Security Group
→ Public Web Endpoint
→ Private PHI subnet controls
→ Private Workload Security Group
→ PHI Application Compute
```

The diagram communicates this approved architectural path.

It does not imply that route tables, NACLs, and Security Groups are physical forwarding devices arranged inline.

Only approved application traffic may proceed from the public endpoint to the private workload tier.

---

## Private Management Traffic

The approved management path is:

```text
Management Compute Instance(s)
→ Management Security Group
→ Shared Services private subnet controls
→ Shared Services private route
→ VPC Peering Connection
→ Patient Platform private route
→ Private PHI subnet controls
→ Private Workload Security Group
→ PHI Application Compute
```

Management services are hosted on the management compute instances.

The compute instances are therefore the source of approved private management traffic.

The connection uses private IP addressing.

VPC peering provides routing, but it does not independently authorize traffic.

Communication must also be permitted by:

- Route tables
- Network ACLs
- Security Groups
- Operating system controls
- Identity and authorization controls
- Application or management service policy

---

## Shared Services Outbound Internet Traffic

The approved Shared Services outbound path is:

```text
Management Compute Instance(s)
Hosting Shared Services
→ Shared Services private route
→ Shared Services NAT Gateway
→ Shared Services public route
→ Shared Services Internet Gateway
→ Approved internet destination
```

This path applies to all approved Shared Services workloads running on the management compute instances, including:

- DNS services
- Logging services
- Monitoring services
- Management services

The path supports:

- Operating system patches
- Software updates
- Package repositories
- Approved external services
- Required established-session responses

Private Shared Services resources do not receive public IP addresses.

---

## Patient Platform Outbound Internet Traffic

The approved Patient Platform outbound path is:

```text
Private PHI Application Compute
→ Patient Platform private route
→ Patient Platform NAT Gateway
→ Patient Platform public route
→ Patient Platform Internet Gateway
→ Approved internet destination
```

This path supports:

- Operating system patches
- Software updates
- Approved package repositories
- Approved external services
- Required established-session responses

No direct internet route exists from the Private PHI Subnet.

---

# Route Table Representation

Route tables determine whether a valid network path exists.

They are not physical appliances.

The architecture overview therefore represents route tables using:

- Subnet-to-route-table associations
- Route-table-to-target relationships

The diagram does not position route tables as devices inline with traffic arrows.

Traffic arrows communicate architectural intent.

Route-table associations explain how the path is enabled.

This follows the CAL diagram principle:

> An architecture diagram should communicate architectural intent, not implementation detail.

It also follows the principle:

> Architecture diagrams should model stable architectural concepts before specific AWS resources.

Specific resources may be shown in the architecture overview when needed to explain the logical network design, but they should not obscure the stable architectural intent.

---

# DNS Considerations

The Shared Services VPC includes DNS Services as a conceptual shared capability running on management compute.

The final implementation must determine whether DNS uses:

- Amazon-provided VPC DNS
- Route 53 private hosted zones
- Route 53 Resolver endpoints
- Shared resolver rules
- Custom DNS instances
- A combination of these services

VPC peering DNS resolution settings must be explicitly reviewed if private DNS names must resolve across the peering connection.

DNS architecture will be defined in greater detail when service discovery and name-resolution requirements are finalized.

The current diagram communicates the DNS service responsibility without committing to a final AWS DNS implementation pattern.

---

# Availability Considerations

The current architecture uses one Availability Zone per VPC.

This is intentional for the current case study phase.

It keeps the design focused on:

- Foundational reuse
- VPC separation
- VPC peering
- Routing
- Trust boundaries
- Management access
- Controlled ingress
- Controlled egress

Known limitations include:

- NAT Gateway dependency on one Availability Zone
- Management compute dependency on one Availability Zone
- PHI application compute dependency on one Availability Zone
- No zonal failover
- No multi-AZ workload distribution
- The final Public Web Endpoint service and availability model have not yet been selected

A production-oriented evolution should consider:

- At least two Availability Zones
- Public and private subnets in each Availability Zone
- A NAT Gateway per Availability Zone
- Zonal route-table alignment
- Multi-AZ management compute
- Multi-AZ application compute
- Public endpoint subnet requirements
- Elimination of unnecessary cross-AZ traffic
- Automated workload failover

High availability is intentionally deferred to a later design phase.

---

# Cost Considerations

The current design contains two NAT Gateways:

- One in the Shared Services VPC
- One in the Patient Platform VPC

This creates:

- Two NAT Gateway hourly charges
- NAT Gateway data-processing charges
- Two Elastic IP associations
- Additional operational and validation requirements

The decision provides:

- Independent VPC egress
- Clear routing ownership
- No reliance on unsupported transitive peering
- Simpler failure-domain ownership
- A clear and teachable architecture

Potential cost-reduction alternatives include:

- VPC endpoints for AWS services
- S3 Gateway Endpoints
- Systems Manager interface endpoints
- Private package repositories
- Scheduled deployment and teardown
- Centralized update repositories
- Centralized egress through Transit Gateway in a larger environment

The least complex architecture is not always the least expensive architecture.

The current design favors clear ownership, correct isolation, and documented architectural tradeoffs.

---

# Terraform Implementation Strategy

CAL-002 will not implement the two VPCs as unrelated duplicated Terraform configurations.

The CAL-001 foundational VPC pattern will be refactored into a reusable local Terraform module.

Proposed structure:

```text
terraform/
├── main.tf
├── variables.tf
├── outputs.tf
├── versions.tf
├── providers.tf
├── terraform.tfvars
└── modules/
    └── vpc-foundation/
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

The root configuration will instantiate the module twice:

```hcl
module "shared_services_vpc" {
  source = "./modules/vpc-foundation"

  # Shared Services configuration
}

module "patient_platform_vpc" {
  source = "./modules/vpc-foundation"

  # Patient Platform configuration
}
```

---

## Foundational Module Responsibilities

The reusable VPC foundation module should support:

- VPC CIDR
- Public subnet CIDR
- Private subnet CIDR
- Availability Zone
- Internet Gateway
- Elastic IP
- NAT Gateway
- Public route table
- Private route table
- Route-table associations
- Resource naming
- Common tags

The module should create the common networking foundation used by both VPCs.

---

## Root Configuration Responsibilities

Purpose-specific resources should remain outside the generic foundation module.

Examples include:

- VPC peering connection
- Peering route entries
- Management Security Group
- Public Ingress Security Group
- Private Workload Security Group
- Detailed NACL policy
- Management compute instances
- Shared operational services
- PHI application compute
- Public Web Endpoint
- Logging implementation
- Monitoring implementation
- DNS implementation

This approach demonstrates genuine reuse without forcing unrelated workload logic into a generic networking module.

---

# Validation Requirements

The implemented environment must be validated against this network design.

Validation must confirm:

- Both VPC CIDRs are correct.
- The VPC CIDRs do not overlap.
- Public and private subnets use the documented CIDRs.
- Subnets are deployed in the intended Availability Zones.
- Each public subnet uses the correct public route table.
- Each private subnet uses the correct private route table.
- Each NAT Gateway is deployed in its own VPC’s public subnet.
- Each NAT Gateway has its own Elastic IP.
- Each public route table points to its own VPC Internet Gateway.
- Each private default route points to its own VPC NAT Gateway.
- No private subnet has a direct route to an Internet Gateway.
- Peering routes exist in both directions.
- Peering routes are limited to approved subnet CIDRs.
- Security Groups match documented traffic requirements.
- NACLs match documented subnet policy.
- Private instances do not receive public IP addresses.
- Shared Services resources can perform approved outbound updates.
- PHI workloads can perform approved outbound updates.
- Management compute can reach approved Patient Platform management destinations.
- Internet hosts cannot initiate direct connections to private workloads.
- The configured architecture matches the architecture overview.
- The architecture overview remains consistent with this network design.
- The deployed architecture is reviewed against relevant AWS Well-Architected Framework guidance.

---

## Diagram Consistency Validation

Validation must confirm that:

- The conceptual architecture identifies the approved VPCs, responsibilities, and peering relationship.
- The conceptual architecture excludes unnecessary implementation detail.
- The architecture overview matches the approved network design.
- VPC and subnet CIDRs match the documented addressing plan.
- Workloads are shown inside the correct subnet boundaries.
- Management services are shown running on management compute instances.
- Network ACLs are shown as subnet-level controls.
- Security Groups are shown as resource-level controls.
- NAT Gateways are shown in public subnets.
- Both NAT Gateways have Elastic IP associations.
- Route tables are represented through subnet associations and route targets.
- Traffic arrows communicate approved architectural paths rather than Terraform dependency order.
- Shared Services outbound traffic represents all approved Shared Services workloads.
- The Public Web Endpoint remains a stable architectural concept until a service is selected.
- Terraform implements the approved architecture overview.
- Deployed AWS resources match the documented design and exported diagrams.

---

# Known Limitations

The current design has the following known limitations:

- Single Availability Zone per VPC
- One NAT Gateway per VPC
- No NAT Gateway zonal redundancy
- No VPC endpoints
- No centralized network inspection
- No AWS Network Firewall
- No Transit Gateway
- No multi-account implementation
- No cross-region resilience
- No finalized cross-VPC DNS implementation
- No deployed workload autoscaling
- No automated reachability tests
- Public Web Endpoint implementation service not yet selected
- Exact NACL rules not yet defined
- Exact application and management ports not yet finalized

These limitations are intentional and provide a roadmap for later architecture phases.

---

# Future Enhancements

Potential future phases include:

- Multi-AZ deployment
- NAT Gateway per Availability Zone
- Route 53 private DNS architecture
- VPC endpoints
- Systems Manager private connectivity
- Centralized egress
- AWS Network Firewall
- Transit Gateway
- Multi-account deployment
- Cross-region connectivity
- VPC Flow Logs
- Reachability Analyzer validation
- Automated network tests
- Public Web Endpoint service selection
- AWS WAF integration where supported
- Auto Scaling
- Centralized observability
- Centralized security monitoring
- Hybrid connectivity
- Disaster recovery design

---

# Summary

CAL-002 applies the CAL-001 foundational VPC pattern twice and extends it into a purpose-specific enterprise architecture.

The Shared Services VPC hosts private management compute running:

- DNS services
- Centralized logging
- Monitoring services
- Management services

The Patient Platform VPC hosts:

- A controlled Public Web Endpoint
- Private PHI application compute
- Independent outbound egress
- Layered security controls

Each VPC owns:

- Its address space
- Its public and private subnets
- Its Internet Gateway
- Its NAT Gateway
- Its Elastic IP
- Its route tables
- Its outbound internet path
- Its security boundaries

The VPC peering connection provides only explicitly routed and authorized private connectivity.

The diagram hierarchy preserves separation between:

```text
Conceptual Architecture
What exists and why it is connected
        ↓
Architecture Overview
How the network is organized and controlled
        ↓
Terraform
Which AWS resources implement the design
        ↓
Validation
Whether the deployed resources match the approved architecture
```

This design creates a clear foundation for reusable Terraform implementation while preserving architectural intent, workload isolation, controlled management access, and independent outbound patching paths.
