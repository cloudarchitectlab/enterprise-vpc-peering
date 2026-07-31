# Security Design

## Purpose

This document defines the security architecture for CAL-002.

It captures security intent, trust boundaries, threat considerations, layered controls, data-protection expectations, monitoring requirements, risks, accepted limitations, and implementation guidance.

This document does not duplicate the complete network topology, addressing plan, or route-table design maintained in `network-design.md`.

It also does not record test execution or evidence; those responsibilities belong to `validation.md`.

Contoso Health is a fictional organization used to provide a realistic enterprise healthcare context for this case study.

---

# Security Scope

The current security design covers:

- Separation of Shared Services and Patient Platform trust boundaries
- Protection of private management workloads
- Protection of private PHI-processing workloads
- Controlled public application ingress
- Controlled outbound internet egress
- Private cross-VPC management traffic
- Route-table, Network ACL, and Security Group policy intent
- Encryption in transit
- Logging and monitoring expectations
- Security validation requirements
- Known risks and deferred security capabilities

The current design does not claim formal HIPAA compliance, regulatory certification, or production readiness.

---

# Security Objectives

The architecture must:

- Protect systems that process or store PHI.
- Apply defense in depth.
- Enforce least privilege.
- Minimize attack surface.
- Separate public, management, and PHI workload trust boundaries.
- Keep management and PHI workloads private by default.
- Prevent direct public access to private workloads.
- Restrict cross-VPC communication to approved paths, protocols, and sources.
- Provide approved outbound access without assigning public IP addresses to private workloads.
- Encrypt communications in transit.
- Support logging, monitoring, investigation, and future compliance controls.
- Record accepted risks and deferred protections.

---

# Security Principles

## Least Privilege

Only the routes, sources, destinations, protocols, ports, identities, and actions required by the approved use case should be permitted.

## Defense in Depth

Security is implemented through multiple independent layers, including:

- VPC boundaries
- Subnet placement
- Route tables
- Network ACLs
- Security Groups
- Identity and access controls
- Encryption
- Operating system controls
- Application authorization
- Logging and monitoring

No individual control is treated as the complete security boundary.

## Default Deny

Traffic and access should be denied unless explicitly required and approved.

## Private by Default

Management workloads and PHI-processing workloads remain in private subnets and do not receive public IP addresses.

## Explicit Trust

VPC peering creates a network path but does not create implicit trust between the VPCs.

Every approved cross-VPC flow must be supported by explicit routing and explicit security policy.

## Separation of Duties

Generic network construction belongs in the reusable VPC module.

Purpose-specific Security Groups, Network ACL rules, workload controls, and application policy remain in the CAL-002 root configuration.

## Traceability

Security requirements, design controls, implementation resources, validation procedures, evidence, and exceptions must be traceable across the documentation set.

---

# Trust Boundaries

## Internet

The internet is untrusted.

Only approved public application traffic may enter the Patient Platform environment through the controlled Public Web Endpoint.

The internet must not initiate connections directly to:

- Shared Services management compute
- Shared Services operational services
- Private PHI application compute
- Private subnet resources

## Patient Platform Public Ingress Boundary

The Patient Platform public subnet contains the controlled Public Web Endpoint and Patient Platform NAT Gateway.

The Public Web Endpoint represents the only approved public application entry concept.

The final AWS service has not yet been selected.

The endpoint must:

- Accept only approved public application protocols.
- Prefer HTTPS.
- Use HTTP only when required for redirection to HTTPS.
- Terminate or enforce approved TLS policy.
- Forward only approved application traffic to private workloads.
- Produce required access and security logs.
- Integrate with the approved monitoring model.
- Avoid exposing private PHI compute directly.

The NAT Gateway is an outbound egress component and is not an inbound application endpoint.

## Patient Platform Private PHI Boundary

The Private PHI Subnet contains workloads that process or store PHI.

These workloads:

- Do not receive public IP addresses.
- Do not have a direct route to an Internet Gateway.
- Accept application traffic only from the approved public application tier.
- Accept management traffic only from approved Shared Services sources.
- Use the Patient Platform NAT Gateway for approved outbound access.
- Are protected by private-subnet NACL policy and workload-specific Security Groups.

## Shared Services Private Management Boundary

The Shared Services private subnet contains management compute hosting conceptual DNS, logging, monitoring, and management services.

These workloads:

- Do not receive public IP addresses.
- Do not expose public SSH or RDP endpoints.
- Use the Shared Services NAT Gateway for approved outbound access.
- Originate approved private management traffic toward Patient Platform workloads.
- Are protected by private-subnet NACL policy and the Management Security Group.

## VPC Peering Boundary

The VPC peering connection permits private IP connectivity between explicitly routed networks.

The current design routes only the approved private subnet CIDRs.

Peering does not:

- Authorize traffic by itself.
- Provide transitive routing.
- Allow one VPC to use the other VPC's NAT Gateway or Internet Gateway.
- Extend trust to public subnets automatically.
- Replace Security Groups, Network ACLs, identity controls, or workload policy.

---

# Threat Considerations

The current architecture considers the following primary threats:

- Direct internet exposure of PHI workloads
- Direct internet exposure of management systems
- Unauthorized administrative access
- Overly broad cross-VPC reachability
- Overly permissive Security Group rules
- Incorrect or overly broad Network ACL rules
- Unintended public IP assignment
- Direct private-subnet routing to an Internet Gateway
- Unencrypted application or management traffic
- Unauthorized outbound internet access
- Missing or incomplete logging
- Configuration drift between Terraform, documentation, diagrams, and deployed resources
- Single-AZ dependency
- Compromise of a trusted management workload
- Incorrect DNS resolution or name-routing assumptions across VPC peering

Detailed application-layer threat modeling is deferred until the application architecture and Public Web Endpoint implementation are selected.

---

# Network Security Controls

## Route Tables

Route tables determine whether a network path exists.

Security intent includes:

- Local routes only for intra-VPC address space.
- Narrow peering routes for approved private subnet CIDRs.
- No peering routes for public subnets unless a future requirement is approved.
- No direct Internet Gateway route from private subnets.
- Private default routes to the NAT Gateway in the same VPC.
- Public default routes to the local VPC Internet Gateway.

Routing establishes reachability but does not independently authorize traffic.

## Network ACLs

Network ACLs provide stateless subnet-level filtering.

Exact rule numbers, protocols, port ranges, directionality, and ephemeral return-port requirements will be finalized during Terraform implementation.

Every NACL design must account for both the requested traffic and the required return traffic.

The custom Network ACLs described in this section are part of the approved architecture but are not included in the current Terraform implementation phase.

The current phase establishes the VPCs, subnets, routing, NAT egress, VPC peering, and workload Security Group controls.

Custom Network ACLs will be implemented and validated as a separate network boundary-protection milestone.

### Shared Services Public Subnet NACL

Policy intent:

- Deny public management ingress.
- Deny public SSH.
- Deny public RDP.
- Allow traffic required by the Shared Services NAT Gateway.
- Allow required return traffic.
- Allow approved outbound internet traffic.
- Avoid permitting public application ingress.

### Shared Services Private Subnet NACL

Policy intent:

- Allow approved management traffic toward Patient Platform private workloads.
- Allow required response traffic from Patient Platform private workloads.
- Allow approved outbound update and service traffic through the Shared Services NAT Gateway.
- Deny unsolicited internet-sourced inbound traffic.
- Deny unnecessary cross-VPC traffic.

### Patient Platform Public Subnet NACL

Policy intent:

- Allow approved HTTP and HTTPS ingress for the Public Web Endpoint.
- Allow required response traffic.
- Deny public SSH.
- Deny public RDP.
- Allow traffic required by the Patient Platform NAT Gateway.
- Allow approved communication from the Public Web Endpoint toward private application workloads.

### Private PHI Subnet NACL

The Patient Platform private subnet contains workloads that represent systems processing or storing protected health information. A dedicated Network ACL is included in the approved architecture to provide an additional subnet-level security boundary.

Policy intent:

- Allow approved application traffic from the public application tier.
- Allow approved management traffic from Shared Services.
- Allow required response traffic.
- Allow approved outbound update and service traffic through the Patient Platform NAT Gateway.
- Deny internet-sourced inbound traffic.
- Deny unnecessary cross-VPC traffic.

The Private PHI Subnet Network ACL complements, rather than replaces, the Private Workload Security Group.

The controls have separate responsibilities:

- Route tables establish the network path.
- The Private PHI Subnet Network ACL controls traffic crossing the subnet boundary.
- The Private Workload Security Group authorizes traffic to individual workload network interfaces.
- The Shared Services Management Security Group identifies the approved management resources.

For approved management traffic, the Network ACL permits traffic from the Shared Services private subnet CIDR (`10.10.11.0/24`) on the documented management ports. The Private Workload Security Group separately permits the same management flow from the Shared Services Management Security Group.

Because Network ACLs are stateless, the implementation must explicitly permit both the initiating traffic and the required response traffic. Application, management, DNS, update, and service flows must be evaluated before the custom Network ACL is associated with the Private PHI Subnet.

All traffic not explicitly permitted by the custom Network ACL is denied.

#### Approved Rule Matrix

The initial Private PHI Subnet Network ACL uses the following rules.

##### Inbound

| Rule | Protocol | Port Range | Source | Purpose |
|------|----------|------------|--------|---------|
| 100 | TCP | 8080 | `10.20.1.0/24` | Application traffic from the Patient Platform public tier |
| 110 | TCP | 22 | `10.10.11.0/24` | Approved management traffic from Shared Services |
| 120 | TCP | 1024–65535 | `0.0.0.0/0` | Return traffic for outbound HTTPS connections |
| `*` | All | All | `0.0.0.0/0` | Implicit deny |

##### Outbound

| Rule | Protocol | Port Range | Destination | Purpose |
|------|----------|------------|-------------|---------|
| 100 | TCP | 1024–65535 | `10.20.1.0/24` | Return traffic to the public application tier |
| 110 | TCP | 1024–65535 | `10.10.11.0/24` | Return traffic to Shared Services management systems |
| 120 | TCP | 443 | `0.0.0.0/0` | Approved HTTPS egress through the Patient Platform NAT Gateway |
| `*` | All | All | `0.0.0.0/0` | Implicit deny |

The initial implementation intentionally limits application traffic to TCP
8080, management traffic to TCP 22, and outbound internet traffic to TCP 443.

Because Network ACLs are stateless, separate rules permit return traffic on
ephemeral TCP ports. The associated Security Groups remain stateful and provide
resource-level authorization.

The initial rule set demonstrates subnet-level filtering and defense in depth.
Additional protocols, ports, and operational dependencies must be evaluated
before production-oriented use.

## Security Groups

Security Groups provide stateful resource-level filtering.

### Management Security Group

Protects Shared Services management compute.

Inbound intent:

- Approved private management sources only.
- Authorized management protocols and ports only.
- No internet-sourced administrative access.
- No public SSH.
- No public RDP.

Outbound intent:

- Approved Patient Platform private destinations only.
- Approved management protocols only.
- Approved update and service destinations.
- Required DNS, logging, monitoring, and operating-system dependencies.

### Public Ingress Security Group

Protects the controlled Public Web Endpoint.

Inbound intent:

- TCP 443 from approved public sources.
- TCP 80 only when required for HTTP-to-HTTPS redirection.
- No SSH.
- No RDP.
- No unnecessary listener ports.

Outbound intent:

- Approved private application destinations only.
- Approved application ports only.
- Required health-check traffic when a final endpoint service is selected.

### Private Workload Security Group

Protects private PHI application compute.

Inbound intent:

- Approved application traffic from the public application tier.
- Approved management traffic from Shared Services.
- No direct internet-sourced traffic.
- No broad inbound access from entire VPCs unless specifically justified.

Outbound intent:

- Required destinations only.
- Approved patching and update services.
- Approved application dependencies.
- Required response traffic.

Where cross-VPC Security Group references are unsupported or inappropriate for the final implementation, approved source CIDRs will be used and documented.

---

# Approved Security Flows

## Public Application Ingress

```text
Internet
→ Patient Platform Internet Gateway
→ Patient Platform public-subnet Network ACL policy
→ Public Ingress Security Group
→ Public Web Endpoint
→ Private PHI subnet Network ACL policy
→ Private Workload Security Group
→ PHI Application Compute
```

Only approved application traffic may proceed from the public endpoint to the private workload tier.

The sequence communicates layered control responsibility and does not imply that Route Tables, Network ACLs, or Security Groups are physical forwarding appliances.

## Private Management Traffic

```text
Shared Services Management Compute
→ Management Security Group
→ Shared Services private-subnet Network ACL policy
→ Shared Services private Route Table
→ VPC Peering Connection
→ Patient Platform private Route Table
→ Private PHI subnet Network ACL policy
→ Private Workload Security Group
→ PHI Application Compute
```

The connection uses private IP addressing.

Approved management access also requires operating system authentication, identity authorization, and management-tool policy.

## Shared Services Outbound Egress

```text
Shared Services Private Workload
→ Management Security Group egress policy
→ Shared Services private-subnet Network ACL policy
→ Shared Services private default route
→ Shared Services NAT Gateway
→ Shared Services public-subnet Network ACL policy
→ Shared Services Internet Gateway
→ Approved internet destination
```

The internet cannot initiate a new session directly to the originating private workload through the NAT Gateway.

## Patient Platform Outbound Egress

```text
Private PHI Application Compute
→ Private Workload Security Group egress policy
→ Private PHI subnet Network ACL policy
→ Patient Platform private default route
→ Patient Platform NAT Gateway
→ Patient Platform public-subnet Network ACL policy
→ Patient Platform Internet Gateway
→ Approved internet destination
```

Outbound access must be restricted to required services and destinations where practical.

---

# Identity and Administrative Access

The network design alone does not provide administrative authorization.

Implementation must define:

- IAM roles for Terraform deployment.
- Least-privilege permissions for operators.
- Instance or workload roles rather than long-lived embedded credentials.
- Approved administrative identities.
- Authentication and authorization for management tools.
- Session logging where supported.
- Credential rotation and secret-storage practices.

Public SSH and RDP access are not approved patterns.

A future implementation should evaluate AWS Systems Manager Session Manager or another private administrative-access method.

---

# Data Protection

## Encryption in Transit

- Public application traffic must use approved TLS.
- HTTP may be used only for redirection to HTTPS where required.
- Management traffic must use encrypted protocols.
- Application traffic between the Public Web Endpoint and private workloads should use encryption where supported and required.
- Private IP connectivity does not replace encryption requirements.

## Encryption at Rest

Any implemented compute volumes, logs, configuration stores, or data services containing sensitive information should use AWS-managed or customer-managed encryption appropriate to the use case.

Detailed data-service encryption requirements will be defined when storage components are added.

## Secrets

Secrets must not be stored in Terraform source, Terraform variable files committed to Git, documentation, diagrams, screenshots, or repository history.

A future implementation should use an approved secrets-management service.

---

# Logging and Monitoring

The architecture must support evidence collection and future operational visibility.

Implementation should evaluate and document:

- AWS CloudTrail
- Amazon CloudWatch
- VPC Flow Logs
- Public Web Endpoint access logs
- NAT Gateway metrics
- Security Group and Network ACL validation evidence
- Operating system and application logs
- Management-session logs
- Alerts for unauthorized or unexpected traffic patterns

The current conceptual Shared Services logging and monitoring capabilities do not imply that a complete centralized logging platform is already implemented.

Centralized logging platform implementation remains out of scope for the current phase.

# PHI and Compliance Considerations

The architecture is designed to demonstrate controls relevant to sensitive healthcare workloads, including:

- Network segmentation
- Private PHI workload placement
- Least-privilege connectivity
- Controlled ingress and egress
- Encryption expectations
- Logging and auditing expectations
- Documented risks and exceptions

The case study does not claim HIPAA certification, compliance attestation, or suitability for production PHI without additional organizational, administrative, contractual, application, data-governance, and operational controls.

The AWS Well-Architected Framework review will evaluate applicable architecture strengths, risks, tradeoffs, and improvement opportunities.

It will not be described as a compliance certification.

---

# Risks and Accepted Limitations

## Single-Availability Zone Design

**Risk**

- Management, NAT, Public Web Endpoint, and PHI workload components may depend on a single Availability Zone.

**Current treatment**

- Accepted for the current learning phase.
- Must be revisited before production-oriented use.

## Public Web Endpoint Not Yet Selected

**Risk**

- Final TLS, scaling, health-check, logging, AWS WAF integration, and multi-AZ requirements remain incomplete.

**Current treatment**

- Model the stable Public Web Endpoint concept.
- Select the implementation only after application requirements are known.

## Broad Outbound Internet Access

**Risk**

- NAT Gateway-based egress may permit broader destinations than required if egress controls are not refined.

**Current treatment**

- Restrict Security Group and Network ACL policy where practical.
- Evaluate VPC Endpoints, proxies, private repositories, domain controls, or centralized inspection in future phases.

## Compromised Management Workload

**Risk**

- A compromised trusted management instance could attempt to use approved peering paths.

**Current treatment**

- Apply least-privilege Security Group rules, identity controls, hardened administration methods, logging, and workload-level authentication.

## Incomplete Centralized Visibility

**Risk**

- Centralized log aggregation and automated compliance monitoring are not yet implemented.

**Current treatment**

- Capture required validation evidence now.
- Treat centralized logging and automated monitoring as future enhancements.

## Network ACL Complexity

**Risk**

- Stateless Network ACL rules can unintentionally block return traffic or become overly permissive.

**Current treatment**

- Document exact directionality and ephemeral-port requirements during implementation.
- Validate both positive and negative traffic cases.

---

# Deferred Security Capabilities

The following are intentionally deferred:

- AWS Network Firewall
- AWS Web Application Firewall
- AWS Shield Advanced
- Centralized egress inspection
- Multi-account security governance
- Identity federation
- Automated compliance monitoring
- Formal threat modeling for the final application architecture
- Security Information and Event Management (SIEM) integration
- Automated incident response
- Multi-Region security operations

Deferral does not mean these controls are unnecessary.

It means their requirements and value must be evaluated in a later, appropriately scoped design phase.

---

# Security Validation Requirements

Validation must confirm, at a minimum:

- Private workloads do not receive public IP addresses.
- Private Route Tables do not contain direct Internet Gateway default routes.
- Each private subnet uses its own VPC's NAT Gateway for approved egress.
- Peering routes include only approved private subnet CIDRs.
- Public SSH and RDP are denied.
- Public ingress is limited to approved application protocols.
- Public application traffic cannot directly target PHI compute.
- Approved management traffic succeeds over private paths.
- Unauthorized cross-VPC traffic fails.
- Required return traffic is permitted.
- Security Group and Network ACL rules match documented intent.
- Diagrams and documentation match deployed controls.
- Evidence is captured without exposing secrets or sensitive identifiers.

Detailed procedures and results belong in `validation.md`.

---

# Security Decisions and Traceability

Major security decisions are recorded in `decisions.md` and, where appropriate, individual ADRs under `docs/adr/`.

Implementation changes that materially alter trust boundaries, public exposure, routing scope, identity design, encryption, or monitoring should trigger:

- Documentation updates
- Diagram review
- Security design review
- Validation plan updates
- A new or updated Architecture Decision Record (ADR)

# Conclusion

This document defines the intended security architecture for CAL-002 and the
security rationale supporting the approved design.

Where implementation has not yet occurred, the documented controls represent
approved architectural intent and planned Terraform milestones rather than
deployed infrastructure.

Detailed implementation procedures are documented in the Terraform
configuration. Validation activities and evidence are maintained in
`validation.md`. Architectural decisions and their rationale are maintained in
`decisions.md` and the associated ADRs.

Together, these artifacts provide traceability from security objectives through
implementation and validation while supporting the Cloud Architect Lab
philosophy of architecture as code.