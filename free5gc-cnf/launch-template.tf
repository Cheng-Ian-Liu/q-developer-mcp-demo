# EC2 Launch Template for Free5GC EKS Node Groups
resource "aws_launch_template" "free5gc_launch_template" {
  name_prefix   = "${var.cluster_name}-launch-template-"
  image_id      = data.aws_ami.eks_worker.id
  instance_type = var.instance_type
  key_name      = data.aws_key_pair.existing.key_name

  vpc_security_group_ids = [
    aws_security_group.eks_node_group_sg.id
  ]

  iam_instance_profile {
    name = aws_iam_instance_profile.eks_node_group_instance_profile.name
  }

  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      volume_size           = var.volume_size
      volume_type           = "gp3"
      delete_on_termination = true
      encrypted             = true
    }
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
    instance_metadata_tags      = "disabled"
  }

  user_data = base64encode(templatefile("${path.module}/templates/user-data.sh", {
    subnet_ids  = join(",", [
      aws_subnet.multus_n2_subnets[0].id,
      aws_subnet.multus_n3_subnets[0].id,
      aws_subnet.multus_n4_subnets[0].id,
      aws_subnet.multus_n6_subnets[0].id
    ])
    sec_grp_ids = aws_security_group.multus_sg.id
    region      = var.aws_region
  }))

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "${var.cluster_name}-worker-node"
    }
  }

  tags = {
    Name = "${var.cluster_name}-launch-template"
  }
}

# Data source for EKS optimized AMI
data "aws_ami" "eks_worker" {
  filter {
    name   = "name"
    values = ["amazon-eks-node-${var.eks_version}-v*"]
  }

  most_recent = true
  owners      = ["602401143452"] # Amazon EKS AMI Account ID
}

# Data source for existing key pair
data "aws_key_pair" "existing" {
  key_name           = "cloud9-keypair"
  include_public_key = true
}
