terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubectl = {
      source  = "gavinbunney/kubectl"
      version = "~> 1.14.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

provider "kubectl" {
  host                   = aws_eks_cluster.free5gc_cluster.endpoint
  cluster_ca_certificate = base64decode(aws_eks_cluster.free5gc_cluster.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.free5gc_cluster.token
}

provider "helm" {
  kubernetes {
    host                   = aws_eks_cluster.free5gc_cluster.endpoint
    cluster_ca_certificate = base64decode(aws_eks_cluster.free5gc_cluster.certificate_authority[0].data)
    token                  = data.aws_eks_cluster_auth.free5gc_cluster.token
  }
}

provider "kubernetes" {
  host                   = aws_eks_cluster.free5gc_cluster.endpoint
  cluster_ca_certificate = base64decode(aws_eks_cluster.free5gc_cluster.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.free5gc_cluster.token
}

data "aws_eks_cluster_auth" "free5gc_cluster" {
  name = aws_eks_cluster.free5gc_cluster.name
}
