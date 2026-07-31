# Validation

## Validation Objective

The objective of this validation is to demonstrate that the deployed infrastructure matches the documented architecture, security design, and Terraform configuration.

Validation is performed using multiple sources of evidence:

- Terraform validation
- Terraform execution plans
- AWS CLI verification
- AWS Management Console verification

---

## Terraform Validation

### Configuration Validation

Terraform configuration was validated prior to deployment.

**Validation Command**

```bash
terraform validate
```

**Expected Result**

```text
Success! The configuration is valid.
```

**Evidence**

- `screenshots/01-Terraform-validate.md`

---

### Deployment Planning

Terraform generated the expected execution plan before deployment.

**Validation Command**

```bash
terraform plan
```

**Expected Result**

```text
Plan: 38 to add, 0 to change, 0 to destroy.
```

**Evidence**

- `screenshots/02-Terraform-plan.md`

---

### Idempotency Verification

After deployment, Terraform was executed again to verify that the deployed infrastructure exactly matched the desired configuration.

**Validation Command**

```bash
terraform plan
```

**Expected Result**

```text
No changes. Your infrastructure matches the configuration.
```

This confirms the deployment is idempotent and that no unexpected infrastructure drift exists immediately following deployment.

**Evidence**

- `screenshots/03-Terraform-plan-no-changes.png`

---

### Deployment Verification

Infrastructure was successfully deployed.

**Validation Command**

```bash
terraform apply
```

**Expected Result**

```text
Apply complete! Resources: 38 added, 0 changed, 0 destroyed.
```

**Evidence**

- `screenshots/04-Terraform-Apply-Success.png`

---

# AWS Infrastructure Validation

## NAT Gateway Validation

Validated that each VPC contains a functional NAT Gateway for approved outbound internet access from private workloads.

Validation confirms:

- Shared Services NAT Gateway deployed
- Patient Platform NAT Gateway deployed
- NAT Gateways are operational
- Private route tables reference the appropriate NAT Gateway

**Evidence**

- `screenshots/05-Table-showing-NAT-Gateways.png`
- `screenshots/13-NAT-Gateway-shared-services.png`
- `screenshots/14-NAT-Gateway-patient-platform.png`

---

## VPC Peering Validation

Validated successful establishment of the VPC Peering Connection.

Validation confirms:

- Peering connection created
- Connection status is **Active**
- Shared Services and Patient Platform VPCs are connected

**Evidence**

- `screenshots/06-VPC-Peering-status.png`
- `screenshots/08-VPC-Peering-Connection.png`

---

## VPC Validation

Validated creation of both VPCs.

Validation confirms:

- Shared Services VPC
- Patient Platform VPC
- Correct CIDR allocation
- Expected regional deployment

**Evidence**

- `screenshots/07-VPCs-screenshot.png`

---

## Network ACL Validation

Validated implementation of the custom Private PHI Network ACL.

Validation confirms:

- Custom Network ACL associated with the Patient Platform private subnet
- TCP 8080 allowed only from the Patient Platform public subnet
- TCP 22 allowed only from the Shared Services private subnet
- Ephemeral return traffic permitted
- Outbound HTTPS permitted
- Implicit deny applied to all other traffic

**Evidence**

- `screenshots/09-Network-ACLs.png`
- `screenshots/09-01-Network-ACLs-Inbound.png`
- `screenshots/09-02-Network-ACLs-Outbound.png`

---

## Security Group Validation

Validated Security Groups implementing workload-level security.

Validation confirms:

- Public Web Security Group
- Private Application Security Group
- Management Security Group

Security Groups enforce workload-level access while Network ACLs provide subnet-level filtering.

**Evidence**

- `screenshots/10-Security-Groups.png`

---

## Internet Gateway Validation

Validated Internet Gateways for both VPCs.

Validation confirms:

- Shared Services Internet Gateway
- Patient Platform Internet Gateway
- Public subnet internet connectivity

**Evidence**

- `screenshots/11-Internet-Gateway-for-shared-services.png`
- `screenshots/12-Internet-Gateway-for-patient-platform.png`

---

## Route Table Validation

Validated routing configuration for both VPCs.

Validation confirms:

### Shared Services

- Public Route Table
- Private Route Table
- NAT Gateway route
- VPC Peering route

### Patient Platform

- Public Route Table
- Private Route Table
- NAT Gateway route
- VPC Peering route

Validation demonstrates that:

- Public traffic is routed through the Internet Gateway.
- Private outbound internet traffic is routed through the NAT Gateway.
- Cross-VPC traffic is routed through the VPC Peering Connection.

**Evidence**

- `screenshots/15-RT-shared-services-public.png`
- `screenshots/16-RT-shared-services-private.png`
- `screenshots/17-RT-patient-platform-public.png`
- `screenshots/18-RT-patient-platform-private.png`

---

# Validation Summary

Validation confirms that:

- Terraform configuration is syntactically valid.
- Infrastructure deployed successfully.
- Terraform state matches the deployed infrastructure with no detected configuration drift immediately following deployment.
- Both VPCs were created as designed.
- VPC Peering is active.
- Route tables correctly support local, internet, and peered communication.
- NAT Gateways provide controlled outbound internet connectivity for private workloads.
- Internet Gateways provide public subnet connectivity.
- Security Groups enforce workload-level access controls.
- Network ACLs provide subnet-level defense in depth.
- The deployed implementation is consistent with the documented architecture, network design, and security design.