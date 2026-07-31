# Architecture and Design Decisions

## Purpose

This document records the major architecture and design decisions for CAL-002.

Each decision captures:

* The selected approach
* The reason for the decision
* Alternatives considered
* Consequences and tradeoffs
* Future review conditions

Detailed or irreversible decisions may later be promoted into individual Architecture Decision Records under:

```text
docs/adr/
```

---

# Decision 1: Build CAL-002 Upon the CAL-001 Networking Foundation

## Decision

CAL-002 will explicitly build upon the architecture developed in CAL-001, AWS Networking Foundations.

Architectural lineage will be demonstrated through the reusable module structure, module documentation, root-module instantiation, decision records, and validation evidence.

A module-level Terraform comment may identify that the pattern evolved from CAL-001. Individual resources will not be labeled as copied code because the module will evolve through refactoring and such comments would become difficult to maintain accurately.

The foundational VPC pattern will be reused for both:

* Shared Services VPC
* Patient Platform VPC

## Rationale

CAL-001 was created to establish a reusable networking baseline, not merely to demonstrate a single isolated VPC.

Reusing the foundation demonstrates:

* Architectural progression
* Pattern reuse
* Consistency
* Reduced implementation duplication
* Increasing design maturity
* A clear portfolio narrative

CAL-002 should show how a validated foundational pattern evolves into an enterprise architecture.

## Alternatives Considered

### Design CAL-002 independently

Rejected because it would duplicate previously completed work and weaken the relationship between the case studies.

### Copy CAL-001 resources without documenting reuse

Rejected because code similarity alone would not clearly communicate architectural lineage.

## Consequences

Positive consequences:

* CAL-001 gains visible long-term purpose.
* CAL-002 demonstrates practical reuse.
* Documentation can compare the foundational and enterprise patterns.
* Terraform can evolve toward modular implementation.

Tradeoffs:

* CAL-001 assumptions must be reviewed before reuse.
* The reusable module must remain generic enough for both VPCs.
* Purpose-specific logic must not be forced into the foundation module.

---

# Decision 2: Use Two Purpose-Specific VPCs

## Decision

The architecture will use:

* A Shared Services VPC
* A Patient Platform VPC

## Rationale

Separate VPCs create distinct network and trust boundaries for:

* Operational services
* Management access
* Logging and monitoring
* Public application delivery
* PHI-processing workloads

This separation reduces unnecessary coupling and supports later multi-account evolution.

## Alternatives Considered

### Single VPC with multiple subnets

Not selected because it provides less separation between shared operational services and PHI workloads.

### Multiple accounts and VPCs immediately

Deferred because account-level governance would add scope before the foundational peering design is complete.

## Consequences

Positive consequences:

* Clear responsibility boundaries
* Independent routing
* Independent internet egress
* Easier future account separation

Tradeoffs:

* More infrastructure
* More route tables
* More NAT Gateway cost
* More security and validation requirements

---

# Decision 3: Use Non-Overlapping CIDR Blocks

## Decision

The VPC CIDRs will be:

```text
Shared Services VPC: 10.10.0.0/16
Patient Platform VPC: 10.20.0.0/16
```

## Rationale

VPC peering requires non-overlapping address space.

The second-octet convention clearly identifies the VPC and leaves room for subnet growth.

## Consequences

Positive consequences:

* Peering compatibility
* Human-readable addressing
* Room for additional subnets and Availability Zones

Tradeoffs:

* Future VPCs must continue coordinated address planning.
* Hybrid connectivity will require checking for overlapping enterprise networks.

---

# Decision 4: Preserve a Consistent Public and Private Subnet Pattern

## Decision

Each VPC will contain:

* One public subnet
* One private subnet

Current subnet convention:

```text
Public tier:  .1.0/24
Private tier: .11.0/24
```

## Rationale

This pattern directly builds upon CAL-001 and provides a consistent structure for:

* Public routing
* Private workload placement
* NAT Gateway egress
* Route-table association
* Future module reuse

## Consequences

Positive consequences:

* Consistent architecture
* Easier Terraform reuse
* Easier diagram interpretation
* Predictable subnet roles

Tradeoffs:

* The pattern may be more infrastructure than a narrowly scoped Shared Services VPC initially requires.
* Multi-AZ expansion will require additional CIDR planning.

---

# Decision 5: Use VPC Peering for Initial Private Connectivity

## Decision

The Shared Services VPC and Patient Platform VPC will be connected through VPC peering.

## Rationale

The architecture currently contains only two VPCs.

VPC peering provides:

* Private IP connectivity
* Low conceptual overhead
* Explicit route control
* A suitable learning progression from CAL-001
* A foundation for discussing non-transitive networking

## Alternatives Considered

### Transit Gateway

Deferred because it adds cost and complexity that are not yet justified for two VPCs.

### Public connectivity

Rejected because management traffic should not traverse the public internet.

### VPN between VPCs

Rejected because native VPC peering is more appropriate for this initial same-region design.

## Consequences

Positive consequences:

* Straightforward private connectivity
* Clear routing model
* Appropriate scope for the current case study

Tradeoffs:

* Non-transitive
* Does not scale efficiently to many VPCs
* Cannot provide shared edge-service routing
* May later be replaced by Transit Gateway

---

# Decision 6: Route Only Approved Private Subnet CIDRs Across Peering

## Decision

Peering routes will initially target the private subnet CIDRs:

```text
Shared Services → 10.20.11.0/24
Patient Platform → 10.10.11.0/24
```

## Rationale

The approved use case requires communication between:

* Shared management resources
* Private Patient Platform resources

The public subnets do not currently require cross-VPC communication.

Using narrower routes communicates the intended reachability boundary.

## Alternatives Considered

### Route the complete remote `/16` CIDR

Not selected for the initial design because it provides broader reachability than currently required.

## Consequences

Positive consequences:

* Clear least-connectivity intent
* Easier architecture review
* Reduced accidental network reachability

Tradeoffs:

* Additional peering routes may be required as shared services expand.
* Route changes must remain synchronized with security policy.

---

# Decision 7: Give Each VPC Independent Internet Egress

## Decision

Each VPC will have its own:

* Public subnet
* Internet Gateway
* Elastic IP
* NAT Gateway
* Public route table
* Private default route

## Rationale

Private resources in both VPCs require controlled outbound connectivity for:

* Patches
* Software updates
* Approved package repositories
* Required external services

VPC peering is non-transitive and cannot be used to route one VPC through another VPC’s NAT Gateway or Internet Gateway.

Independent egress preserves correct routing ownership.

## Alternatives Considered

### Use the Patient Platform NAT Gateway for Shared Services

Rejected because VPC peering does not support transitive access through the peer’s NAT Gateway or Internet Gateway.

### No internet egress for Shared Services

Rejected because management and operational resources require a defined update path.

### Centralized egress VPC

Deferred until a later Transit Gateway or Cloud WAN architecture phase.

### Use only VPC endpoints

Potential future optimization, but not all update and external service requirements are currently known.

## Consequences

Positive consequences:

* Correct and understandable routing
* Independent VPC operation
* No unsupported transitive dependency
* Explicit patching path for Shared Services

Tradeoffs:

* Two NAT Gateway hourly charges
* Additional Elastic IP usage
* Additional routing and validation
* Single-AZ dependency in the current phase

---

# Decision 8: Keep Private Resources Without Public IP Addresses

## Decision

The following resources will not receive public IP addresses:

* Shared Services compute
* Management compute
* Private PHI application compute

## Rationale

Private workloads should not be directly addressable from the public internet.

Outbound access is provided through NAT Gateways.

Management access is provided through approved private paths.

## Consequences

Positive consequences:

* Reduced public exposure
* Clear separation between ingress and workload tiers
* Better alignment with least-exposure principles

Tradeoffs:

* Management and troubleshooting require private access methods.
* NAT Gateways or VPC endpoints are required for outbound dependencies.

---

# Decision 9: Model NACLs as Subnet Controls and Security Groups as Resource Controls

## Decision

Architecture diagrams will place:

* Network ACLs inside their associated subnet boundary
* Security Groups adjacent to the resources they protect
* Compute and services inside their deployment subnet

## Rationale

The diagram must teach the reader:

* Where resources live
* Which boundary applies
* Which controls operate at subnet level
* Which controls protect resources

The diagram communicates architectural intent rather than Terraform dependency order.

## Consequences

Positive consequences:

* More understandable diagrams
* Consistent visual language
* Clear security layering

Tradeoffs:

* A connection such as `NACL → Security Group → Workload` must not be interpreted as a literal AWS resource dependency or forwarding chain.
* Supporting documentation must explain the abstraction.

---

# Decision 10: Represent Public Application Ingress Through a Controlled Endpoint

## Decision

The Patient Platform public subnet will contain a controlled Public Web Endpoint.

Architecture diagrams will represent the stable public-ingress capability rather than selecting a specific AWS service before the application protocol, availability, security, scaling, and traffic-management requirements are known.

## Rationale

The application requires an approved public entry point while private PHI workloads remain inaccessible directly from the internet.

A stable architectural concept preserves the design intent without prematurely committing to an Application Load Balancer, Network Load Balancer, API Gateway, CloudFront distribution, or another delivery service.

This follows the CAL diagram principle that architecture diagrams should model stable architectural concepts before specific AWS resources.

## Status

Approved at the architectural-concept level.

The specific AWS implementation remains deferred until the following are finalized:

* Availability requirements
* Protocol requirements
* Scaling requirements
* Application architecture
* TLS requirements
* AWS Web Application Firewall integration requirements
* Logging and monitoring requirements
* Number of Availability Zones
* Health-check and traffic-management requirements

## Alternatives Considered

* Generic Public Web Endpoint concept
* Application Load Balancer
* Network Load Balancer
* API Gateway
* CloudFront with an approved origin
* Another approved AWS-native application-delivery service
* Direct instance ingress

Direct instance ingress is rejected because private PHI workloads must not be directly exposed to the internet.

The remaining implementation alternatives are deferred until application requirements justify selection.

## Consequences

The current diagrams and documentation use the Public Web Endpoint concept.

The documentation and diagrams must be updated when a specific implementation service is selected.

The selected service may introduce additional requirements, including:

* Multi-Availability Zone subnet placement
* TLS certificate management
* Application-layer or transport-layer routing
* Health checks
* Scaling
* Access logging
* Security integrations
* AWS Web Application Firewall integration

Implementation-specific resources must not be represented as approved architecture before the decision is made.

---

# Decision 11: Defer Multi-AZ Deployment

## Decision

The initial architecture will use one Availability Zone per VPC.

## Rationale

The current phase focuses on:

* Foundational reuse
* Purpose-specific VPC design
* Peering
* Routing
* Controlled ingress
* Controlled egress
* Security boundaries

Adding multi-AZ infrastructure now would increase diagram and Terraform complexity before these core concepts are implemented and validated.

## Consequences

Known limitations:

* No zonal redundancy
* One NAT Gateway per VPC in one Availability Zone
* Workload dependence on one Availability Zone
* Public endpoint implementation may be constrained

A later phase must revisit:

* Additional subnets
* NAT Gateway per Availability Zone
* Multi-AZ compute
* Load-balancer requirements
* Zonal routing

---

# Decision 12: Refactor the CAL-001 Pattern Into a Reusable Terraform Module

## Decision

During Terraform implementation, the CAL-001 networking pattern will be refactored into a reusable local module.

CAL-002 will instantiate that module twice:

```text
module "shared_services_vpc"
module "patient_platform_vpc"
```

## Module Responsibilities

The foundational module should manage common networking components:

* VPC
* Public subnet
* Private subnet
* Internet Gateway
* Elastic IP
* NAT Gateway
* Public route table
* Private route table
* Route-table associations
* Common naming
* Common tags

## Root Configuration Responsibilities

The CAL-002 root configuration should manage purpose-specific components:

* VPC peering
* Peering routes
* Security Groups
* NACL rules
* Shared Services workloads
* Patient Platform workloads
* Public application endpoint
* Logging and monitoring services

## Rationale

This approach demonstrates actual reuse rather than copying nearly identical Terraform resources.

It also preserves separation between:

* Generic network foundation
* Architecture-specific policy
* Workload-specific resources

## Alternatives Considered

### Duplicate all Terraform resources

Rejected because duplication would weaken maintainability and fail to demonstrate the intended reuse of CAL-001.

### Build one large module containing all CAL-002 resources

Rejected because it would combine generic networking with workload-specific concerns and reduce reusability.

### Publish a remote Terraform module immediately

Deferred until the local module has been implemented, tested, and stabilized.

## Consequences

Positive consequences:

* Reduced duplication
* Demonstrable pattern reuse
* Consistent VPC construction
* Easier future case studies
* Potential future CAL module library

Tradeoffs:

* Initial refactoring effort
* Module interface design
* Need to avoid overgeneralization
* Module changes can affect both VPC instances

---

# Decision 13: Keep Purpose-Specific Security Outside the Generic VPC Module

## Decision

Security Groups, detailed NACL rules, and workload-specific policies will remain outside the generic foundational module unless a rule is truly common to all module instances.

## Rationale

The Shared Services VPC and Patient Platform VPC have different trust requirements.

Examples:

* Management access
* Public HTTPS ingress
* PHI application traffic
* Cross-VPC administration
* Workload-specific outbound access

Placing these policies inside a generic module would make the module difficult to understand and reuse.

## Consequences

Positive consequences:

* Clear policy ownership
* Generic module remains reusable
* Security intent remains visible in the root architecture

Tradeoffs:

* Root Terraform contains more resources.
* Some common NACL scaffolding may need a carefully designed module interface.

---

# Decision 14: Treat Architecture Documentation as a Machine-Readable Engineering Interface

## Decision

The requirements, network design, architecture, security design, deployment plan, validation plan, and diagrams will be maintained as structured engineering artifacts.

## Rationale

During CAL-002, structured Markdown documentation produced most of the required architecture diagrams when provided to an AI-assisted diagramming tool.

This suggests that engineering documentation can serve as:

* Human-readable design material
* Inputs to diagram agents
* Inputs to Terraform agents
* Inputs to validation agents
* Inputs to future CAL automation

## Consequences

Positive consequences:

* Better human review
* Better AI-assisted workflows
* Consistent downstream artifacts
* Progress toward Knowledge as Code

Tradeoffs:

* Documentation structure must remain disciplined.
* Ambiguous language can create incorrect downstream outputs.
* Human architectural review remains required.

---

# Decision 15: Validate the Configured Architecture Against the Documented Architecture

## Decision

Validation will include a comparison between:

* Requirements
* Architecture documentation
* Network design
* Security design
* Mermaid diagrams
* Terraform configuration
* Terraform plan
* Terraform state
* Deployed AWS resources

The configured system will also be reviewed against relevant AWS Well-Architected Framework guidance.

## Rationale

Successful deployment does not prove that the correct architecture was deployed.

Validation must confirm both technical function and architectural intent.

## Consequences

Positive consequences:

* Stronger portfolio evidence
* Reduced documentation drift
* Better design accountability
* Clearer human-in-the-loop review

Tradeoffs:

* Additional validation effort
* Evidence must be captured and maintained
* Design changes require synchronized documentation updates

---

# Future ADR Candidates

The following decisions may warrant individual Architecture Decision Records:

* Reusable CAL VPC foundation module
* VPC peering versus Transit Gateway
* Independent versus centralized NAT egress
* Public application endpoint selection
* Multi-AZ expansion
* Cross-account deployment
* DNS resolution across VPC boundaries
* Security Group referencing versus CIDR-based cross-VPC rules
* VPC endpoint strategy
* Centralized network inspection
