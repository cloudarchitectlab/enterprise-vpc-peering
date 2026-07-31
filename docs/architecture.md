# Architecture

## Purpose

This document tells the end-to-end architectural story for CAL-002, Enterprise VPC Peering.

It explains the business context, major environments, trust boundaries, approved traffic paths, architectural choices, and intended evolution of the solution without duplicating the detailed specifications maintained in the supporting design documents.

Contoso Health is a fictional organization used to provide a realistic enterprise healthcare context for this case study.

Detailed network specifications are maintained in `network-design.md`.

Detailed security intent and control design are maintained in `security-design.md`.

Implementation testing and evidence are maintained in `validation.md`.

---

# Overview

CAL-002 demonstrates secure private communication between two Amazon Virtual Private Clouds using AWS VPC Peering:

- Shared Services VPC
- Patient Platform VPC

The Shared Services VPC hosts operational capabilities used to administer, observe, and support the patient-facing environment.

The Patient Platform VPC hosts a controlled public application entry point and private workloads that process or store Protected Health Information.

The architecture separates operational services from patient workloads, preserves independent routing and security ownership, and permits only explicitly approved communication between the environments.

Security in the current case-study scope is provided through network segmentation, private workload placement, explicit routing, controlled ingress and egress, Security Groups, and Network ACLs.

Advanced security services, centralized inspection, automated compliance monitoring, formal regulatory certification, and production-grade high availability are intentionally deferred.

---

# Business Context

Contoso Health requires a network architecture that:

- Separates enterprise management capabilities from patient-facing workloads.
- Protects systems that process or store PHI.
- Allows approved public application traffic without exposing private PHI workloads directly to the internet.
- Allows approved management traffic over private network paths.
- Supports controlled outbound access for patches, updates, package repositories, and approved external services.
- Can evolve toward larger multi-account, multi-AZ, and centralized networking patterns.

---

# Architectural Objectives

The architecture must:

- Provide private connectivity between the two VPCs.
- Preserve distinct trust and administrative boundaries.
- Use non-overlapping IP address ranges.
- Keep PHI and management compute private.
- Minimize internet-facing resources.
- Use explicit routes and least-privilege security controls.
- Provide independent outbound egress for each VPC.
- Be deployed and managed through Terraform.
- Remain understandable without requiring readers to inspect implementation code.
- Demonstrate how the CAL-001 networking foundation evolves into a reusable enterprise pattern.

---

# Conceptual Architecture

The conceptual architecture identifies the two major environments and their responsibilities.

The Shared Services VPC provides:

- DNS services
- Centralized logging concepts
- Monitoring services
- Management services

The Patient Platform VPC provides:

- Public application ingress
- Application workloads
- Business services
- Private PHI-processing workloads

The two environments communicate through AWS VPC Peering.

![Conceptual Architecture](../diagrams/exported/conceptual-architecture.svg)

The conceptual diagram intentionally excludes CIDR blocks, subnets, route tables, gateways, Security Groups, Network ACLs, and Terraform resource names.

Its purpose is to answer:

> What are the major environments, what responsibilities do they have, and how are they related?

---

# End-to-End Architecture

## Shared Services Environment

The Shared Services VPC contains a public subnet and a private subnet.

The public subnet exists only to support the Shared Services NAT Gateway and its Elastic IP address. It does not host public applications, public management endpoints, public SSH endpoints, or public RDP endpoints.

The private subnet contains management compute that hosts the current conceptual shared capabilities:

- DNS
- Logging
- Monitoring
- Management services

These workloads do not receive public IP addresses.

Approved outbound traffic from the Shared Services private subnet uses the Shared Services NAT Gateway for operating system patches, software updates, approved package repositories, and authorized external services.

## Patient Platform Environment

The Patient Platform VPC also contains a public subnet and a private subnet.

The public subnet supports two controlled functions:

- A Public Web Endpoint that receives approved public application traffic
- A NAT Gateway that provides outbound internet access for private PHI workloads

The specific AWS service used to implement the Public Web Endpoint has not yet been selected.

The architecture intentionally models the stable requirement before selecting an Application Load Balancer, Network Load Balancer, API Gateway, CloudFront distribution, or another AWS-native delivery service.

The private PHI subnet contains application compute that processes or stores PHI.

These workloads do not receive public IP addresses and do not have a direct route to an Internet Gateway.

## Private Inter-VPC Connectivity

AWS VPC Peering provides private IP connectivity between the Shared Services and Patient Platform VPCs.

The current architecture routes only the approved private subnet CIDRs across the peering connection.

The primary approved cross-VPC path is:

```text
Shared Services Management Compute
→ Shared Services private routing and security controls
→ VPC Peering Connection
→ Patient Platform private routing and security controls
→ Private PHI Application Compute
```

VPC peering provides network reachability but does not independently authorize traffic.

Communication must also be allowed by route tables, Network ACLs, Security Groups, operating system controls, identity controls, and application or management policy.

## Public Application Ingress

Approved public application traffic follows this architectural path:

```text
Internet
→ Patient Platform Internet Gateway
→ Patient Platform public subnet controls
→ Public Web Endpoint
→ Private PHI subnet controls
→ Private PHI Application Compute
```

The Public Web Endpoint is the only approved public application entry concept.

Private PHI workloads are not directly addressable from the public internet.

## Controlled Outbound Egress

Each VPC maintains its own Internet Gateway, public subnet, NAT Gateway, Elastic IP address, public route table, and private default route.

This is required because VPC peering is non-transitive and cannot be used to route one VPC through another VPC's NAT Gateway or Internet Gateway.

Inter-VPC traffic itself does not require an Internet Gateway, NAT Gateway, VPN connection, or public IP addressing.

The NAT Gateways exist for approved outbound internet access from private workloads, not for peering traffic.

---

# Architecture Characteristics

## Private Connectivity

Inter-VPC communication uses private IP addresses and remains on the AWS network.

## Explicit Routing

Each VPC contains intentional routes for local traffic, approved peering destinations, and approved outbound internet access.

## Independent Boundaries

Each VPC retains separate:

- CIDR space
- Subnets
- Route tables
- Internet egress
- Security controls
- Administrative responsibility

## Layered Security

The design applies multiple control layers:

1. Route tables establish whether a network path exists.
2. Network ACLs provide subnet-level stateless filtering.
3. Security Groups provide resource-level stateful filtering.
4. Workload, identity, encryption, and application controls govern authorized use.

No individual control is treated as the complete security boundary.

## Foundational Reuse

CAL-002 evolves the networking pattern implemented and validated in CAL-001.

The CAL-001 VPC pattern is refactored into a reusable Terraform module and instantiated twice:

```text
module "shared_services_vpc"
module "patient_platform_vpc"
```

This demonstrates architectural lineage through reusable structure rather than undocumented code duplication.

## Architecture as Code

The conceptual and architecture-overview diagrams are maintained as Mermaid source files and exported artifacts.

The diagrams communicate architectural intent and stable concepts before implementation-specific AWS services.

---

# Reliability and Availability

The current architecture uses one Availability Zone per VPC.

This keeps the current case-study phase focused on foundational reuse, VPC separation, peering, routing, trust boundaries, controlled ingress, controlled egress, and private management access.

Known limitations include:

- No zonal redundancy
- One NAT Gateway per VPC in a single Availability Zone
- Single-AZ management compute
- Single-AZ PHI application compute
- No automated zonal failover
- The final Public Web Endpoint service and availability model remain undecided

A production-oriented evolution should use multiple Availability Zones, aligned public and private subnets, zonal NAT Gateways, distributed workloads, health checks, and an approved multi-AZ application-delivery service.

---

# Cost Considerations

AWS VPC Peering is appropriate for the current two-VPC architecture because it provides direct private connectivity without introducing centralized transit infrastructure.

The architecture nevertheless includes two NAT Gateways because each VPC requires independent outbound internet egress for private workloads.

Primary recurring cost considerations include:

- Two NAT Gateway hourly charges
- NAT Gateway data-processing charges
- Inter-VPC data transfer where applicable
- Elastic IP usage
- Compute and logging resources introduced during implementation

Potential future cost optimizations include:

- VPC endpoints for AWS services
- S3 Gateway Endpoints
- Systems Manager interface endpoints
- Private package repositories
- Scheduled deployment and teardown
- Centralized egress when a larger Transit Gateway architecture justifies it

The current design favors correct isolation, clear routing ownership, and teachable architecture over the lowest possible recurring cost.

---

# Security Scope and Limitations

The architecture provides a defensible network-security foundation, but it does not claim to be a complete production healthcare platform or a formal compliance implementation.

The current case study intentionally defers:

- AWS Network Firewall
- AWS Web Application Firewall
- AWS Shield Advanced
- Centralized inspection
- Identity federation
- Centralized logging platform implementation
- Automated compliance monitoring
- Formal regulatory certification

Applicable security strengths, risks, tradeoffs, and deferred improvements will be reviewed against the AWS Well-Architected Framework and recorded in the validation documentation.

---

# Future Evolution

The architecture can evolve toward:

- Multi-Availability Zone deployment
- Multiple AWS accounts
- Cross-account VPC peering
- Transit Gateway
- Centralized egress and inspection
- Route 53 Resolver endpoints and shared DNS rules
- VPC endpoints
- Systems Manager-based administration
- Centralized logging and monitoring
- Automated compliance controls
- Multi-region resiliency
- Hybrid connectivity through VPN or Direct Connect

These capabilities should be introduced only when requirements justify the additional complexity, cost, and operational responsibility.

---

# Supporting Documentation

- `requirements.md` defines what the solution must accomplish.
- `network-design.md` defines topology, addressing, routing, subnet placement, gateways, peering, and approved network paths.
- `security-design.md` defines trust boundaries, threats, security intent, control policy, data protection, monitoring, risks, and deferred protections.
- `decisions.md` records architecture and design decisions and their tradeoffs.
- `deployment.md` documents implementation prerequisites and deployment procedures.
- `validation.md` defines tests, evidence, results, exceptions, and AWS Well-Architected review findings.
- `engineering-review.md` captures improvements to CAL methods, standards, templates, and future case studies.
