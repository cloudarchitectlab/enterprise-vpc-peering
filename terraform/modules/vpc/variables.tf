variable "name" {
  description = "Name used to identify the VPC and its related resources."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block assigned to the VPC."
  type        = string
}

variable "availability_zone" {
  description = "Availability Zone in which the VPC subnets will be created."
  type        = string
}

variable "public_subnet_cidr" {
  description = "IPv4 CIDR block assigned to the public subnet."
  type        = string
}

variable "private_subnet_cidr" {
  description = "IPv4 CIDR block assigned to the private subnet."
  type        = string
}

variable "enable_internet_gateway" {
  description = "Whether to create an Internet Gateway and public default route for the VPC."
  type        = bool
  default     = false
}

variable "enable_nat_gateway" {
  description = "Whether to create a NAT Gateway for outbound internet access from the private subnet."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional tags applied to resources created by this module."
  type        = map(string)
  default     = {}
}
