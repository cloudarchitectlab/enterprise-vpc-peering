variable "aws_region" {
  description = "AWS region in which the CAL-002 architecture will be deployed."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name used to identify resources belonging to this case study."
  type        = string
  default     = "cal-002-enterprise-vpc-peering"
}

variable "common_tags" {
  description = "Tags applied to all AWS resources through the AWS provider."
  type        = map(string)

  default = {
    Project     = "CAL-002"
    Environment = "lab"
    ManagedBy   = "Terraform"
  }
}

variable "management_source_cidr" {
  description = "CIDR block permitted to initiate SSH connections to management workloads in the Shared Services VPC."
  type        = string
  default     = "10.10.11.0/24"
}