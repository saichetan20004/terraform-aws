provider "aws" {
  region = var.region
}

# -------------------------
# VPC
# -------------------------

resource "aws_vpc" "efs_vpc" {
  cidr_block = var.vpc_cidr

  tags = {
    Name = "efs-vpc"
  }
}

# -------------------------
# Subnets (2 AZ required)
# -------------------------

resource "aws_subnet" "subnet_a" {
  vpc_id            = aws_vpc.efs_vpc.id
  cidr_block        = "10.20.1.0/24"
  availability_zone = "${var.region}a"
}

resource "aws_subnet" "subnet_b" {
  vpc_id            = aws_vpc.efs_vpc.id
  cidr_block        = "10.20.2.0/24"
  availability_zone = "${var.region}b"
}

# -------------------------
# Security Group for EFS
# -------------------------

resource "aws_security_group" "efs_sg" {
  name   = "efs-sg"
  vpc_id = aws_vpc.efs_vpc.id

  ingress {
    description = "NFS"
    from_port   = 2049
    to_port     = 2049
    protocol    = "tcp"
    cidr_blocks = ["10.20.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# -------------------------
# EFS File System
# -------------------------

resource "aws_efs_file_system" "efs" {
  creation_token = var.efs_name
  encrypted      = true

  tags = {
    Name = var.efs_name
  }
}

# -------------------------
# Mount Targets (REQUIRED)
# -------------------------

resource "aws_efs_mount_target" "mt_a" {
  file_system_id  = aws_efs_file_system.efs.id
  subnet_id       = aws_subnet.subnet_a.id
  security_groups = [aws_security_group.efs_sg.id]
}

resource "aws_efs_mount_target" "mt_b" {
  file_system_id  = aws_efs_file_system.efs.id
  subnet_id       = aws_subnet.subnet_b.id
  security_groups = [aws_security_group.efs_sg.id]
}