# ==========================================
# 1. AMAZON LINUX 2023 AMI
# ==========================================

data "aws_ami" "al2023" {
  count       = var.ami_id == "" ? 1 : 0
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}


# ==========================================
# 2. CREATE VPC
# ==========================================

resource "aws_vpc" "cinepass" {
  cidr_block           = "10.40.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "cinepass-vpc"
  }
}


# ==========================================
# 3. CREATE PUBLIC SUBNET
# ==========================================

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.cinepass.id
  cidr_block              = "10.40.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "cinepass-public-subnet"
  }
}


# ==========================================
# 4. INTERNET GATEWAY
# ==========================================

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.cinepass.id

  tags = {
    Name = "cinepass-igw"
  }
}


# ==========================================
# 5. PUBLIC ROUTE TABLE
# ==========================================

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.cinepass.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "cinepass-public-routes"
  }
}


# ==========================================
# 6. ROUTE TABLE ASSOCIATION
# ==========================================

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}


# ==========================================
# 7. SECURITY GROUP
# ==========================================

resource "aws_security_group" "web" {
  name_prefix = "cinepass-web-"
  description = "CinePass HTTP and restricted SSH access"
  vpc_id      = aws_vpc.cinepass.id

  # Allow HTTP traffic

  ingress {
    description = "HTTP website access"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"

    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow SSH only from your approved IP

  ingress {
    description = "SSH administration"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"

    cidr_blocks = [var.admin_ip_cidr]
  }

  # Allow outbound traffic

  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"

    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "cinepass-web-sg"
  }
}


# ==========================================
# 8. CREATE EC2 INSTANCE
# ==========================================

resource "aws_instance" "web" {

  ami = var.ami_id != "" ? var.ami_id : data.aws_ami.al2023[0].id

  instance_type = var.instance_type

  subnet_id = aws_subnet.public.id

  vpc_security_group_ids = [
    aws_security_group.web.id
  ]

  key_name = var.ssh_key_name

  associate_public_ip_address = true

  # Install Nginx and Node Exporter

  user_data = file("${path.module}/cloud-init.sh")

  user_data_replace_on_change = true

  metadata_options {
    http_tokens = "required"
  }

  # EBS Storage

  root_block_device {
    volume_size = 16
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name = "cinepass-web"
  }

  depends_on = [
    aws_route_table_association.public
  ]
}


# ==========================================
# 9. S3 BUCKET NAMES
# ==========================================

locals {
  buckets = toset([
    "artifacts",
    "recovery",
    "evidence"
  ])
}


# ==========================================
# 10. CREATE THREE S3 BUCKETS
# ==========================================

resource "aws_s3_bucket" "project" {

  for_each = local.buckets

  bucket = "cinepass-${var.team_name}-${each.key}-${var.bucket_suffix}"

  tags = {
    Purpose = each.key
  }
}


# ==========================================
# 11. BLOCK PUBLIC ACCESS TO S3
# ==========================================

resource "aws_s3_bucket_public_access_block" "private" {

  for_each = aws_s3_bucket.project

  bucket = each.value.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


# ==========================================
# 12. ENABLE S3 VERSIONING
# ==========================================

resource "aws_s3_bucket_versioning" "versioning" {

  for_each = aws_s3_bucket.project

  bucket = each.value.id

  versioning_configuration {
    status = "Enabled"
  }
}


# ==========================================
# 13. ENABLE S3 ENCRYPTION
# ==========================================

resource "aws_s3_bucket_server_side_encryption_configuration" "encryption" {

  for_each = aws_s3_bucket.project

  bucket = each.value.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}