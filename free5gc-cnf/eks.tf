# EKS Cluster
resource "aws_eks_cluster" "free5gc_cluster" {
  name     = var.cluster_name
  role_arn = aws_iam_role.eks_cluster_role.arn
  version  = var.eks_version

  vpc_config {
    subnet_ids              = concat(aws_subnet.public_subnets[*].id, aws_subnet.private_subnets[*].id)
    endpoint_private_access = true
    endpoint_public_access  = true
    security_group_ids      = [aws_security_group.eks_control_plane_sg.id]
  }

  access_config {
    authentication_mode = "API_AND_CONFIG_MAP"
  }

  enabled_cluster_log_types = ["api", "audit", "authenticator", "controllerManager", "scheduler"]

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy,
    aws_iam_role_policy_attachment.eks_service_policy,
  ]

  tags = {
    Name = var.cluster_name
  }
}

# EKS Add-on: VPC CNI
resource "aws_eks_addon" "vpc_cni" {
  cluster_name = aws_eks_cluster.free5gc_cluster.name
  addon_name   = "vpc-cni"
  
  depends_on = [aws_eks_cluster.free5gc_cluster]

  tags = {
    Name = "${var.cluster_name}-vpc-cni-addon"
  }
}

# EKS Add-on: Kube Proxy
resource "aws_eks_addon" "kube_proxy" {
  cluster_name = aws_eks_cluster.free5gc_cluster.name
  addon_name   = "kube-proxy"
  
  depends_on = [aws_eks_cluster.free5gc_cluster]

  tags = {
    Name = "${var.cluster_name}-kube-proxy-addon"
  }
}

# EKS Node Group 1: Free5GC Control Plane
resource "aws_eks_node_group" "free5gc_control_plane" {
  cluster_name    = aws_eks_cluster.free5gc_cluster.name
  node_group_name = "free5gc-control-plane"
  node_role_arn   = aws_iam_role.eks_node_group_role.arn
  subnet_ids      = [aws_subnet.private_subnets[0].id]

  capacity_type = var.capacity_type
  ami_type      = var.ami_type

  scaling_config {
    desired_size = var.free5gc_control_plane_config.desired_size
    max_size     = var.free5gc_control_plane_config.max_size
    min_size     = var.free5gc_control_plane_config.min_size
  }

  launch_template {
    id      = aws_launch_template.free5gc_launch_template.id
    version = "$Latest"
  }

  labels = var.free5gc_control_plane_config.labels

  depends_on = [
    aws_iam_role_policy_attachment.eks_worker_node_policy,
    aws_iam_role_policy_attachment.eks_cni_policy,
    aws_iam_role_policy_attachment.ec2_container_registry_read_only,
    aws_iam_role_policy_attachment.ssm_managed_instance_core,
    aws_iam_role_policy_attachment.s3_read_only_access,
    aws_iam_role_policy_attachment.cloudwatch_agent_server_policy,
    aws_iam_role_policy_attachment.eks_node_group_custom_policy_attachment,
  ]

  tags = {
    Name = "${var.cluster_name}-free5gc-control-plane"
  }
}

# EKS Node Group 2: UERANSIM
resource "aws_eks_node_group" "ueransim" {
  cluster_name    = aws_eks_cluster.free5gc_cluster.name
  node_group_name = "ueransim"
  node_role_arn   = aws_iam_role.eks_node_group_role.arn
  subnet_ids      = [aws_subnet.private_subnets[0].id]

  capacity_type = var.capacity_type
  ami_type      = var.ami_type

  scaling_config {
    desired_size = var.ueransim_config.desired_size
    max_size     = var.ueransim_config.max_size
    min_size     = var.ueransim_config.min_size
  }

  launch_template {
    id      = aws_launch_template.free5gc_launch_template.id
    version = "$Latest"
  }

  labels = var.ueransim_config.labels

  depends_on = [
    aws_iam_role_policy_attachment.eks_worker_node_policy,
    aws_iam_role_policy_attachment.eks_cni_policy,
    aws_iam_role_policy_attachment.ec2_container_registry_read_only,
    aws_iam_role_policy_attachment.ssm_managed_instance_core,
    aws_iam_role_policy_attachment.s3_read_only_access,
    aws_iam_role_policy_attachment.cloudwatch_agent_server_policy,
    aws_iam_role_policy_attachment.eks_node_group_custom_policy_attachment,
  ]

  tags = {
    Name = "${var.cluster_name}-ueransim"
  }
}

# EKS Node Group 3a: UPF1
resource "aws_eks_node_group" "upf1" {
  cluster_name    = aws_eks_cluster.free5gc_cluster.name
  node_group_name = "upf1"
  node_role_arn   = aws_iam_role.eks_node_group_role.arn
  subnet_ids      = [aws_subnet.private_subnets[0].id]

  capacity_type = var.capacity_type
  ami_type      = var.ami_type

  scaling_config {
    desired_size = var.upf1_config.desired_size
    max_size     = var.upf1_config.max_size
    min_size     = var.upf1_config.min_size
  }

  launch_template {
    id      = aws_launch_template.free5gc_launch_template.id
    version = "$Latest"
  }

  labels = var.upf1_config.labels

  depends_on = [
    aws_iam_role_policy_attachment.eks_worker_node_policy,
    aws_iam_role_policy_attachment.eks_cni_policy,
    aws_iam_role_policy_attachment.ec2_container_registry_read_only,
    aws_iam_role_policy_attachment.ssm_managed_instance_core,
    aws_iam_role_policy_attachment.s3_read_only_access,
    aws_iam_role_policy_attachment.cloudwatch_agent_server_policy,
    aws_iam_role_policy_attachment.eks_node_group_custom_policy_attachment,
  ]

  tags = {
    Name = "${var.cluster_name}-upf1"
  }
}

# EKS Node Group 3b: UPF2
resource "aws_eks_node_group" "upf2" {
  cluster_name    = aws_eks_cluster.free5gc_cluster.name
  node_group_name = "upf2"
  node_role_arn   = aws_iam_role.eks_node_group_role.arn
  subnet_ids      = [aws_subnet.private_subnets[0].id]

  capacity_type = var.capacity_type
  ami_type      = var.ami_type

  scaling_config {
    desired_size = var.upf2_config.desired_size
    max_size     = var.upf2_config.max_size
    min_size     = var.upf2_config.min_size
  }

  launch_template {
    id      = aws_launch_template.free5gc_launch_template.id
    version = "$Latest"
  }

  labels = var.upf2_config.labels

  depends_on = [
    aws_iam_role_policy_attachment.eks_worker_node_policy,
    aws_iam_role_policy_attachment.eks_cni_policy,
    aws_iam_role_policy_attachment.ec2_container_registry_read_only,
    aws_iam_role_policy_attachment.ssm_managed_instance_core,
    aws_iam_role_policy_attachment.s3_read_only_access,
    aws_iam_role_policy_attachment.cloudwatch_agent_server_policy,
    aws_iam_role_policy_attachment.eks_node_group_custom_policy_attachment,
  ]

  tags = {
    Name = "${var.cluster_name}-upf2"
  }
}
