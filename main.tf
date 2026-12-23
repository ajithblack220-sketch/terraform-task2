
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# AWS Mumbai
provider "aws" {
  region = "ap-south-1"
}

# AWS Virginia
provider "aws" {
  alias  = "virginia"
  region = "us-east-1"
}

# Amazon Linux 2023 AMI - Mumbai
data "aws_ami" "mumbai" {
  most_recent = true
  owners      = ["137112412989"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

# Amazon Linux 2023 AMI - Virginia
data "aws_ami" "virginia" {
  provider    = aws.virginia
  most_recent = true
  owners      = ["137112412989"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

# -------------------------
# MUMBAI NETWORK
# -------------------------

resource "aws_vpc" "mumbai" {
  cidr_block           = "10.10.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "Terraform-Task2-Mumbai-VPC"
  }
}

resource "aws_subnet" "mumbai" {
  vpc_id                  = aws_vpc.mumbai.id
  cidr_block              = "10.10.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "Terraform-Task2-Mumbai-Subnet"
  }
}

resource "aws_internet_gateway" "mumbai" {
  vpc_id = aws_vpc.mumbai.id

  tags = {
    Name = "Terraform-Task2-Mumbai-IGW"
  }
}

resource "aws_route_table" "mumbai" {
  vpc_id = aws_vpc.mumbai.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.mumbai.id
  }

  tags = {
    Name = "Terraform-Task2-Mumbai-Route"
  }
}

resource "aws_route_table_association" "mumbai" {
  subnet_id      = aws_subnet.mumbai.id
  route_table_id = aws_route_table.mumbai.id
}

resource "aws_security_group" "mumbai" {
  name   = "terraform-task2-mumbai-sg"
  vpc_id = aws_vpc.mumbai.id

  ingress {
    description = "HTTP for Nginx"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Terraform-Task2-Mumbai-SG"
  }
}

# -------------------------
# VIRGINIA NETWORK
# -------------------------

resource "aws_vpc" "virginia" {
  provider             = aws.virginia
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "Terraform-Task2-Virginia-VPC"
  }
}

resource "aws_subnet" "virginia" {
  provider                = aws.virginia
  vpc_id                  = aws_vpc.virginia.id
  cidr_block              = "10.20.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "Terraform-Task2-Virginia-Subnet"
  }
}

resource "aws_internet_gateway" "virginia" {
  provider = aws.virginia
  vpc_id   = aws_vpc.virginia.id

  tags = {
    Name = "Terraform-Task2-Virginia-IGW"
  }
}

resource "aws_route_table" "virginia" {
  provider = aws.virginia
  vpc_id   = aws_vpc.virginia.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.virginia.id
  }

  tags = {
    Name = "Terraform-Task2-Virginia-Route"
  }
}

resource "aws_route_table_association" "virginia" {
  provider       = aws.virginia
  subnet_id      = aws_subnet.virginia.id
  route_table_id = aws_route_table.virginia.id
}

resource "aws_security_group" "virginia" {
  provider = aws.virginia
  name     = "terraform-task2-virginia-sg"
  vpc_id   = aws_vpc.virginia.id

  ingress {
    description = "HTTP for Nginx"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Terraform-Task2-Virginia-SG"
  }
}

# -------------------------
# MUMBAI EC2 + NGINX
# -------------------------

resource "aws_instance" "mumbai" {
  ami                         = data.aws_ami.mumbai.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.mumbai.id
  vpc_security_group_ids      = [aws_security_group.mumbai.id]
  associate_public_ip_address = true

  user_data = <<-EOF
    #!/bin/bash
    dnf install -y nginx
    systemctl enable nginx
    systemctl start nginx
  EOF

  tags = {
    Name = "Terraform-Task2-Mumbai-Nginx"
  }
}

# -------------------------
# VIRGINIA EC2 + NGINX
# -------------------------

resource "aws_instance" "virginia" {
  provider                    = aws.virginia
  ami                         = data.aws_ami.virginia.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.virginia.id
  vpc_security_group_ids      = [aws_security_group.virginia.id]
  associate_public_ip_address = true

  user_data = <<-EOF
    #!/bin/bash
    dnf install -y nginx
    systemctl enable nginx
    systemctl start nginx
  EOF

  tags = {
    Name = "Terraform-Task2-Virginia-Nginx"
  }
}

# -------------------------
# OUTPUTS
# -------------------------

output "mumbai_instance" {
  value = {
    id        = aws_instance.mumbai.id
    public_ip = aws_instance.mumbai.public_ip
    region    = "ap-south-1"
  }
}

output "virginia_instance" {
  value = {
    id        = aws_instance.virginia.id
    public_ip = aws_instance.virginia.public_ip
    region    = "us-east-1"
  }
}
