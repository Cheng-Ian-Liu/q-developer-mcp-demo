variable "aws_region" {
  description = "AWS region for Free5GC deployment"
  type        = string
  default     = "us-west-2"
}

variable "cluster_name" {
  description = "EKS cluster name for Free5GC"
  type        = string
  default     = "free5gc-eks-cluster"
}

variable "eks_version" {
  description = "EKS cluster version"
  type        = string
  default     = "1.30"
}

variable "instance_type" {
  description = "EC2 instance type for EKS worker nodes"
  type        = string
  default     = "m6i.4xlarge"
}

variable "ami_type" {
  description = "AMI type for EKS worker nodes"
  type        = string
  default     = "AL2023_x86_64_STANDARD"
}

variable "volume_size" {
  description = "EBS volume size for worker nodes"
  type        = number
  default     = 20
}

variable "capacity_type" {
  description = "Capacity type for EKS node groups"
  type        = string
  default     = "ON_DEMAND"
}

# VPC Configuration
variable "vpc_cidr" {
  description = "CIDR block for Free5GC VPC"
  type        = string
  default     = "10.100.0.0/16"
}

# Availability Zones
variable "availability_zones" {
  description = "Availability zones for Free5GC deployment"
  type        = list(string)
  default     = ["us-west-2a", "us-west-2b"]
}

# Public Management Subnets
variable "public_subnet_cidrs" {
  description = "CIDR blocks for public management subnets"
  type        = list(string)
  default     = ["10.100.0.0/24", "10.100.1.0/24"]
}

# Private Kubernetes Subnets
variable "private_subnet_cidrs" {
  description = "CIDR blocks for private Kubernetes subnets"
  type        = list(string)
  default     = ["10.100.2.0/24", "10.100.3.0/24"]
}

# Multus N2 Subnets
variable "multus_n2_subnet_cidrs" {
  description = "CIDR blocks for Multus N2 subnets"
  type        = list(string)
  default     = ["10.100.4.0/24", "10.100.8.0/24"]
}

# Multus N3 Subnets
variable "multus_n3_subnet_cidrs" {
  description = "CIDR blocks for Multus N3 subnets"
  type        = list(string)
  default     = ["10.100.5.0/24", "10.100.9.0/24"]
}

# Multus N4 Subnets
variable "multus_n4_subnet_cidrs" {
  description = "CIDR blocks for Multus N4 subnets"
  type        = list(string)
  default     = ["10.100.6.0/24", "10.100.10.0/24"]
}

# Multus N6 Subnets
variable "multus_n6_subnet_cidrs" {
  description = "CIDR blocks for Multus N6 subnets"
  type        = list(string)
  default     = ["10.100.7.0/24", "10.100.11.0/24"]
}

# Node Group Configurations
variable "free5gc_control_plane_config" {
  description = "Configuration for Free5GC Control Plane node group"
  type = object({
    min_size     = number
    desired_size = number
    max_size     = number
    labels       = map(string)
  })
  default = {
    min_size     = 1
    desired_size = 1
    max_size     = 3
    labels       = { "cnf" = "free5gc-az1" }
  }
}

variable "ueransim_config" {
  description = "Configuration for UERANSIM node group"
  type = object({
    min_size     = number
    desired_size = number
    max_size     = number
    labels       = map(string)
  })
  default = {
    min_size     = 1
    desired_size = 1
    max_size     = 1
    labels       = { "cnf" = "ueransim-az1" }
  }
}

variable "upf1_config" {
  description = "Configuration for UPF1 node group"
  type = object({
    min_size     = number
    desired_size = number
    max_size     = number
    labels       = map(string)
  })
  default = {
    min_size     = 1
    desired_size = 1
    max_size     = 1
    labels       = { "cnf" = "free5gc-upf1-az1" }
  }
}

variable "upf2_config" {
  description = "Configuration for UPF2 node group"
  type = object({
    min_size     = number
    desired_size = number
    max_size     = number
    labels       = map(string)
  })
  default = {
    min_size     = 1
    desired_size = 1
    max_size     = 1
    labels       = { "cnf" = "free5gc-upf2-az1" }
  }
}

variable "kubelet_extra_args" {
  description = "Extra arguments for kubelet"
  type        = string
  default     = "--cpu-manager-policy=static"
}
