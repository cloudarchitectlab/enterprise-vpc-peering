# Requirements

## Purpose

This document defines the business, technical, security, operational, and validation requirements for the Contoso Health enterprise network architecture.

Contoso Health is a fictional organization used to provide a realistic enterprise healthcare context for this case study.

The solution must support secure communication between enterprise management services and a patient platform containing Protected Health Information (PHI), while remaining scalable, maintainable, and suitable for Infrastructure as Code deployments.

---

# Business Requirements

- Provide secure enterprise networking for Contoso Health.
- Protect systems that process or store Protected Health Information (PHI).
- Separate enterprise management services from patient-facing workloads.
- Support future growth without major architectural redesign.
- Demonstrate enterprise cloud architecture best practices.
- Produce documentation suitable for architecture review, implementation, validation, and future reuse.

---

# Technical Requirements

- Deploy infrastructure using Terraform.
- Implement separate VPCs for Shared Services and Patient Platform.
- Connect the VPCs using VPC Peering.
- Use private networking for inter-VPC communication.
- Use non-overlapping CIDR ranges.
- Use public and private subnet separation in each VPC.
- Provide independent internet egress for each VPC.
- Provide controlled outbound internet access for approved private workloads.
- Use explicit route-table entries for local, peering, and approved internet paths.
- Support future expansion to Transit Gateway, multi-account, multi-AZ, and centralized networking architectures.
- Produce complete architecture, design, deployment, validation, decision, and review documentation.

---

# Security Requirements

- Apply defense in depth throughout the architecture.
- Enforce least privilege at every network boundary.
- Keep PHI workloads in private subnets.
- Keep management workloads in private subnets.
- Minimize public internet exposure.
- Restrict management access to approved administrative systems and protocols.
- Prevent direct public SSH or RDP access.
- Encrypt communications in transit.
- Separate public-ingress, management, and PHI workload trust boundaries.
- Use Security Groups for stateful resource-level controls.
- Use Network ACLs for subnet-level stateless controls where required by the design.
- Support logging, auditing, and future operational monitoring.
- Document accepted risks, deferred controls, and known limitations.

---

# In Scope

The current implementation includes:

- Shared Services VPC
- Patient Platform VPC
- VPC Peering
- Non-overlapping VPC CIDR ranges
- Public and private subnets in each VPC
- One Availability Zone per VPC for the current phase
- Independent Internet Gateway connectivity for each VPC
- One NAT Gateway and dedicated Elastic IP address in each VPC
- Controlled outbound internet access for approved private workloads
- Public and private route tables
- Explicit VPC peering routes between approved private subnet CIDRs
- Security Groups
- Dedicated Network ACLs protecting subnet boundaries
- Layered network segmentation
- A controlled Public Web Endpoint architectural concept
- Approved HTTPS ingress with HTTP-to-HTTPS redirection where required
- Private management connectivity from Shared Services to Patient Platform workloads
- Terraform implementation
- Architecture as Code diagrams
- Architecture documentation
- Network design documentation
- Security design documentation
- Deployment documentation
- Validation documentation and evidence
- Architecture and design decisions
- Engineering review and lessons learned
- AWS Well-Architected Framework review of applicable strengths, risks, tradeoffs, and deferred improvements

---

# Out of Scope

The following capabilities are intentionally deferred:

- Transit Gateway
- AWS Network Firewall
- AWS Web Application Firewall (AWS WAF)
- AWS Shield Advanced
- Site-to-Site VPN
- Direct Connect
- Multi-account landing zone
- Identity federation
- Centralized logging platform implementation
- Automated compliance monitoring
- Formal HIPAA certification or regulatory attestation
- Multi-Availability Zone deployment
- Multi-region deployment
- Centralized egress inspection
- Production-grade high availability
- Selection and implementation of the final Public Web Endpoint service

---

# Assumptions

- Administrative systems reside within the Shared Services VPC.
- Patient workloads communicate over private network paths.
- Internet access is limited to approved ingress and egress paths.
- Public-facing services terminate TLS before forwarding traffic to private application workloads.
- Shared Services workloads require controlled outbound connectivity for patches, updates, approved package repositories, and approved external services.
- Private PHI workloads require controlled outbound connectivity for patches, updates, approved package repositories, and approved external services.
- VPC peering traffic does not traverse the public internet.
- The current case-study phase favors clarity and controlled scope over production-grade high availability.

---

# Constraints

- Minimize operational cost while preserving correct routing and architectural clarity.
- Favor AWS managed services where practical.
- Avoid unnecessary public exposure.
- Keep the architecture modular and reusable.
- Maintain documentation alongside implementation.
- Keep the foundational VPC module generic.
- Keep purpose-specific security and workload policy outside the reusable VPC module.
- Avoid claiming regulatory certification or production readiness.

---

# Success Criteria

The implementation is considered successful when:

- Infrastructure deploys successfully with Terraform.
- Terraform formatting and validation complete successfully.
- The Terraform plan is reviewed before deployment.
- Required AWS resources are created as documented.
- Required network connectivity is functional.
- VPC peering routes permit only the approved private subnet paths.
- PHI workloads remain isolated within private subnets.
- Management workloads remain isolated within private subnets.
- Internet-facing resources are minimized.
- Private workloads use NAT Gateways rather than direct Internet Gateway routes.
- Layered security controls function as designed.
- Direct public SSH and RDP access are not permitted.
- Architecture diagrams match the deployed architecture.
- Validation evidence is captured and archived.
- Documentation accurately reflects the deployed architecture.
- The deployed architecture is reviewed against the AWS Well-Architected Framework, with applicable strengths, risks, tradeoffs, and deferred improvements documented.
- Disposable resources are destroyed after validation when appropriate.
