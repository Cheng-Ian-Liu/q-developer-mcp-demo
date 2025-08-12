# VPC
resource "aws_vpc" "free5gc_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.cluster_name}-vpc"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "free5gc_igw" {
  vpc_id = aws_vpc.free5gc_vpc.id

  tags = {
    Name = "${var.cluster_name}-igw"
  }
}

# Elastic IPs for NAT Gateways
resource "aws_eip" "nat_gateway_eips" {
  count  = length(var.availability_zones)
  domain = "vpc"

  depends_on = [aws_internet_gateway.free5gc_igw]

  tags = {
    Name = "${var.cluster_name}-nat-eip-${var.availability_zones[count.index]}"
  }
}

# Public Management Subnets
resource "aws_subnet" "public_subnets" {
  count = length(var.public_subnet_cidrs)

  vpc_id                  = aws_vpc.free5gc_vpc.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.cluster_name}-public-subnet-${var.availability_zones[count.index]}"
    Type = "Public"
  }
}

# Private Kubernetes Subnets
resource "aws_subnet" "private_subnets" {
  count = length(var.private_subnet_cidrs)

  vpc_id            = aws_vpc.free5gc_vpc.id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name                                        = "${var.cluster_name}-private-subnet-${var.availability_zones[count.index]}"
    Type                                        = "Private"
    "kubernetes.io/role/internal-elb"           = "1"
    "kubernetes.io/cluster/${var.cluster_name}" = "owned"
  }
}

# Multus N2 Subnets
resource "aws_subnet" "multus_n2_subnets" {
  count = length(var.multus_n2_subnet_cidrs)

  vpc_id            = aws_vpc.free5gc_vpc.id
  cidr_block        = var.multus_n2_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name = "${var.cluster_name}-multus-n2-subnet-${var.availability_zones[count.index]}"
    Type = "Multus-N2"
  }
}

# Multus N3 Subnets
resource "aws_subnet" "multus_n3_subnets" {
  count = length(var.multus_n3_subnet_cidrs)

  vpc_id            = aws_vpc.free5gc_vpc.id
  cidr_block        = var.multus_n3_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name = "${var.cluster_name}-multus-n3-subnet-${var.availability_zones[count.index]}"
    Type = "Multus-N3"
  }
}

# Multus N4 Subnets
resource "aws_subnet" "multus_n4_subnets" {
  count = length(var.multus_n4_subnet_cidrs)

  vpc_id            = aws_vpc.free5gc_vpc.id
  cidr_block        = var.multus_n4_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name = "${var.cluster_name}-multus-n4-subnet-${var.availability_zones[count.index]}"
    Type = "Multus-N4"
  }
}

# Multus N6 Subnets
resource "aws_subnet" "multus_n6_subnets" {
  count = length(var.multus_n6_subnet_cidrs)

  vpc_id            = aws_vpc.free5gc_vpc.id
  cidr_block        = var.multus_n6_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name = "${var.cluster_name}-multus-n6-subnet-${var.availability_zones[count.index]}"
    Type = "Multus-N6"
  }
}

# NAT Gateways
resource "aws_nat_gateway" "nat_gateways" {
  count = length(var.availability_zones)

  allocation_id = aws_eip.nat_gateway_eips[count.index].id
  subnet_id     = aws_subnet.public_subnets[count.index].id

  depends_on = [aws_internet_gateway.free5gc_igw]

  tags = {
    Name = "${var.cluster_name}-nat-gateway-${var.availability_zones[count.index]}"
  }
}

# Public Route Table
resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.free5gc_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.free5gc_igw.id
  }

  tags = {
    Name = "${var.cluster_name}-public-route-table"
  }
}

# Private Route Tables
resource "aws_route_table" "private_route_tables" {
  count = length(var.availability_zones)

  vpc_id = aws_vpc.free5gc_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_gateways[count.index].id
  }

  tags = {
    Name = "${var.cluster_name}-private-route-table-${var.availability_zones[count.index]}"
  }
}

# Multus Route Tables
resource "aws_route_table" "multus_route_tables" {
  count = length(var.availability_zones)

  vpc_id = aws_vpc.free5gc_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_gateways[count.index].id
  }

  tags = {
    Name = "${var.cluster_name}-multus-route-table-${var.availability_zones[count.index]}"
  }
}

# Public Subnet Route Table Associations
resource "aws_route_table_association" "public_subnet_associations" {
  count = length(aws_subnet.public_subnets)

  subnet_id      = aws_subnet.public_subnets[count.index].id
  route_table_id = aws_route_table.public_route_table.id
}

# Private Subnet Route Table Associations
resource "aws_route_table_association" "private_subnet_associations" {
  count = length(aws_subnet.private_subnets)

  subnet_id      = aws_subnet.private_subnets[count.index].id
  route_table_id = aws_route_table.private_route_tables[count.index].id
}

# Multus N2 Subnet Route Table Associations
resource "aws_route_table_association" "multus_n2_subnet_associations" {
  count = length(aws_subnet.multus_n2_subnets)

  subnet_id      = aws_subnet.multus_n2_subnets[count.index].id
  route_table_id = aws_route_table.multus_route_tables[count.index].id
}

# Multus N3 Subnet Route Table Associations
resource "aws_route_table_association" "multus_n3_subnet_associations" {
  count = length(aws_subnet.multus_n3_subnets)

  subnet_id      = aws_subnet.multus_n3_subnets[count.index].id
  route_table_id = aws_route_table.multus_route_tables[count.index].id
}

# Multus N4 Subnet Route Table Associations
resource "aws_route_table_association" "multus_n4_subnet_associations" {
  count = length(aws_subnet.multus_n4_subnets)

  subnet_id      = aws_subnet.multus_n4_subnets[count.index].id
  route_table_id = aws_route_table.multus_route_tables[count.index].id
}

# Multus N6 Subnet Route Table Associations
resource "aws_route_table_association" "multus_n6_subnet_associations" {
  count = length(aws_subnet.multus_n6_subnets)

  subnet_id      = aws_subnet.multus_n6_subnets[count.index].id
  route_table_id = aws_route_table.multus_route_tables[count.index].id
}

# EKS Control Plane Security Group
resource "aws_security_group" "eks_control_plane_sg" {
  name        = "${var.cluster_name}-control-plane-sg"
  description = "Security group for EKS control plane"
  vpc_id      = aws_vpc.free5gc_vpc.id

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.cluster_name}-control-plane-sg"
  }
}

# EKS Node Group Security Group
resource "aws_security_group" "eks_node_group_sg" {
  name        = "${var.cluster_name}-node-group-sg"
  description = "Security group for EKS node group"
  vpc_id      = aws_vpc.free5gc_vpc.id

  ingress {
    description = "Node to node communication"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    self        = true
  }

  ingress {
    description = "Control plane communication"
    from_port   = 1025
    to_port     = 65535
    protocol    = "tcp"
    security_groups = [aws_security_group.eks_control_plane_sg.id]
  }

  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "ICMP ping"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.cluster_name}-node-group-sg"
  }
}

# Multus Security Group
resource "aws_security_group" "multus_sg" {
  name        = "${var.cluster_name}-multus-sg"
  description = "Security group for Multus ENIs"
  vpc_id      = aws_vpc.free5gc_vpc.id

  ingress {
    description = "Allow all access"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.cluster_name}-multus-sg"
  }
}
