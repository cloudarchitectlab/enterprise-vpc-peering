# Deployment

## Deployment Objective

Deploy the Enterprise VPC Peering architecture into AWS using Terraform, verify that the infrastructure is successfully provisioned, and validate that the deployed implementation matches the documented architecture.

---

# Prerequisites

Deployment requires:

- AWS account with appropriate IAM permissions
- AWS CLI configured with valid credentials
- Terraform v1.5 or later
- AWS Provider v5.x
- Git
- Project source code

Deployment was performed in:

- AWS Region: `us-east-1`

---

# Deployment Workflow

Deployment follows the standard CAL workflow:

1. Initialize Terraform providers.
2. Format Terraform configuration.
3. Validate Terraform configuration.
4. Review the execution plan.
5. Apply the infrastructure.
6. Validate the deployed environment.
7. Destroy disposable lab resources after validation.

---

# Terraform Commands

```bash
terraform init

terraform fmt -recursive

terraform validate

terraform plan

terraform apply
```

---

# Deployment Results

Successful deployment created:

- Shared Services VPC
- Patient Platform VPC
- Public and Private subnets
- Internet Gateways
- NAT Gateways
- Route Tables
- VPC Peering Connection
- Security Groups
- Private PHI Network ACL

Terraform reported:

```text
Apply complete! Resources: 38 added, 0 changed, 0 destroyed.
```

Deployment was followed by a second Terraform plan which confirmed:

```text
No changes. Your infrastructure matches the configuration.
```

This demonstrates that the deployed infrastructure is consistent with the Terraform configuration and that no immediate configuration drift exists.

---

# Validation

Validation activities are documented separately in:

- `validation.md`

Validation includes:

- Terraform validation
- Terraform execution planning
- Idempotency verification
- AWS Management Console verification
- AWS CLI verification
- Security validation
- Routing validation

---

# Cleanup

The environment is intended for laboratory and portfolio use.

After validation is complete, remove all deployed resources:

```bash
terraform destroy
```

---

# Notes

This deployment intentionally provisions a disposable laboratory environment rather than a production deployment.

The deployment demonstrates:

- Reusable Terraform module design
- Multi-VPC architecture
- VPC Peering
- Layered network security
- Controlled internet egress through NAT Gateways
- Infrastructure as Code validation
- Reproducible cloud infrastructure deployment