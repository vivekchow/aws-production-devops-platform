
# ============================================================
# TaskFlow Production - AWS Networking
# Region: us-east-1
# ============================================================

# -------------------- VPC --------------------

resource "aws_vpc" "taskflow" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "taskflow-prod-vpc"
  }
}

# -------------------- Public Subnets --------------------

resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.taskflow.id
  cidr_block              = "10.0.0.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "taskflow-public-a"
  }
}

resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.taskflow.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "taskflow-public-b"
  }
}

# -------------------- Application Subnets --------------------

resource "aws_subnet" "app_private_a" {
  vpc_id            = aws_vpc.taskflow.id
  cidr_block        = "10.0.16.0/20"
  availability_zone = "us-east-1a"

  tags = {
    Name = "taskflow-app-private-a"
  }
}

resource "aws_subnet" "app_private_b" {
  vpc_id            = aws_vpc.taskflow.id
  cidr_block        = "10.0.32.0/20"
  availability_zone = "us-east-1b"

  tags = {
    Name = "taskflow-app-private-b"
  }
}

# -------------------- Database Subnets --------------------

resource "aws_subnet" "db_private_a" {
  vpc_id            = aws_vpc.taskflow.id
  cidr_block        = "10.0.64.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "taskflow-db-private-a"
  }
}

resource "aws_subnet" "db_private_b" {
  vpc_id            = aws_vpc.taskflow.id
  cidr_block        = "10.0.65.0/24"
  availability_zone = "us-east-1b"

  tags = {
    Name = "taskflow-db-private-b"
  }
}

# -------------------- Internet Gateway --------------------

resource "aws_internet_gateway" "taskflow" {
  vpc_id = aws_vpc.taskflow.id

  tags = {
    Name = "taskflow-prod-igw"
  }
}

# ============================================================
# NAT GATEWAY A - EXISTING
# ============================================================

resource "aws_eip" "nat_a" {
  domain = "vpc"
}

resource "aws_nat_gateway" "nat_a" {
  allocation_id = aws_eip.nat_a.id
  subnet_id     = aws_subnet.public_a.id

  tags = {
    Name = "taskflow-prod-nat-a"
  }

  depends_on = [aws_internet_gateway.taskflow]
}

# ============================================================
# NAT GATEWAY B - NEW
# ============================================================

resource "aws_eip" "nat_b" {
  domain = "vpc"

  tags = {
    Name = "taskflow-prod-nat-b-eip"
  }
}

resource "aws_nat_gateway" "nat_b" {
  allocation_id = aws_eip.nat_b.id
  subnet_id     = aws_subnet.public_b.id

  tags = {
    Name = "taskflow-prod-nat-b"
  }

  depends_on = [aws_internet_gateway.taskflow]
}

# ============================================================
# ROUTE TABLES
# ============================================================

# Public route table - shared by both public subnets.
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.taskflow.id

  tags = {
    Name = "taskflow-public-rt"
  }
}

# Existing private route table is retained for App AZ A.
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.taskflow.id

  tags = {
    Name = "taskflow-private-rt"
  }
}

# New application route table for AZ B.
resource "aws_route_table" "app_private_b" {
  vpc_id = aws_vpc.taskflow.id

  tags = {
    Name = "taskflow-app-private-b-rt"
  }
}

# Dedicated database route table.
# No default internet route is configured.
resource "aws_route_table" "db_private" {
  vpc_id = aws_vpc.taskflow.id

  tags = {
    Name = "taskflow-db-private-rt"
  }
}

# ============================================================
# ROUTES
# ============================================================

# Public subnets use the Internet Gateway.
resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.taskflow.id
}

# Application AZ A uses NAT Gateway A.
resource "aws_route" "private_nat" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat_a.id
}

# Application AZ B uses NAT Gateway B.
resource "aws_route" "app_private_nat_b" {
  route_table_id         = aws_route_table.app_private_b.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat_b.id
}

# No default route for the database route table.
# The VPC-local route is created automatically by AWS.

# ============================================================
# PUBLIC SUBNET ASSOCIATIONS
# ============================================================

resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

# ============================================================
# APPLICATION SUBNET ASSOCIATIONS
# ============================================================

# App AZ A remains on the existing private route table.
resource "aws_route_table_association" "app_private_a" {
  subnet_id      = aws_subnet.app_private_a.id
  route_table_id = aws_route_table.private.id
}

# App AZ B moves to its dedicated route table.
resource "aws_route_table_association" "app_private_b" {
  subnet_id      = aws_subnet.app_private_b.id
  route_table_id = aws_route_table.app_private_b.id
}

# ============================================================
# DATABASE SUBNET ASSOCIATIONS
# ============================================================

# Both DB subnets move to the isolated database route table.
resource "aws_route_table_association" "db_private_a" {
  subnet_id      = aws_subnet.db_private_a.id
  route_table_id = aws_route_table.db_private.id
}

resource "aws_route_table_association" "db_private_b" {
  subnet_id      = aws_subnet.db_private_b.id
  route_table_id = aws_route_table.db_private.id
}

# ============================================================
# SECURITY GROUPS
# ============================================================

# ALB Security Group
resource "aws_security_group" "alb" {
  name        = "taskflow-alb-sg"
  description = "This is for ALB"
  vpc_id      = aws_vpc.taskflow.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EKS Node Security Group
resource "aws_security_group" "eks" {
  name        = "taskflow-eks-node-sg"
  description = "This is for EKS"
  vpc_id      = aws_vpc.taskflow.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# RDS Security Group
resource "aws_security_group" "rds" {
  name        = "taskflow-rds-sg"
  description = "This is for RDS"
  vpc_id      = aws_vpc.taskflow.id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.eks.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
