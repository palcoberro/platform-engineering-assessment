resource "aws_vpc" "app_vpc" {
  cidr_block           = var.vpc_cidr_blocks
  enable_dns_support   = "true"
  enable_dns_hostnames = "true"

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

# ------------------------------------------------------------------------------
# Public Subnets
# These subnets are accessible from the internet and will host:
# - Application Load Balancer (ALB)
# - NAT Gateways (to provide internet access to private subnets)
# ------------------------------------------------------------------------------
resource "aws_subnet" "public_subnet" {
  count                   = length(var.public_subnet_cidr_blocks)
  vpc_id                  = aws_vpc.app_vpc.id
  cidr_block              = var.public_subnet_cidr_blocks[count.index]
  availability_zone       = data.aws_availability_zones.regional_az.names[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet-${count.index + 1}"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.app_vpc.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.app_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

# For internal communication inside VPC
  route {
    cidr_block = var.vpc_cidr_blocks
    gateway_id = "local"
  }

  tags = {
    Name = "${var.project_name}-public-route-table"
  }
}

resource "aws_route_table_association" "public_route_table_association" {
  count          = length(aws_subnet.public_subnet)
  subnet_id      = aws_subnet.public_subnet[count.index].id
  route_table_id = aws_route_table.public_route_table.id
}

# ------------------------------------------------------------------------------
# Private Subnets with NAT
#
# These subnets are not directly accessible from the internet.
# They host ECS Fargate containers and route outbound traffic through NAT gateways
# in the public subnets, allowing internet access.
# Each subnet is deployed in a separate Availability Zone for high availability.
# ------------------------------------------------------------------------------
resource "aws_subnet" "private_subnet" {
  count             = length(var.private_subnet_cidr_blocks)
  vpc_id            = aws_vpc.app_vpc.id
  cidr_block        = var.private_subnet_cidr_blocks[count.index]
  availability_zone = data.aws_availability_zones.regional_az.names[count.index]
  map_public_ip_on_launch = false

  tags = {
    Name = "private-subnet-${count.index + 1}"
  }
}

resource "aws_eip" "nat_eip_az" {
  count = length(aws_subnet.public_subnet)
  tags = {
    Name = "NAT-IP-AZ${count.index + 1}"
  }
}

resource "aws_nat_gateway" "nat_gateway" {
  count         = length(aws_subnet.public_subnet)
  allocation_id = aws_eip.nat_eip_az[count.index].id
  subnet_id     = aws_subnet.public_subnet[count.index].id

  tags = {
    Name = "NAT-Gateway-AZ${count.index + 1}"
  }
}

resource "aws_route_table" "private_route_table" {
  count  = length(aws_subnet.private_subnet)
  vpc_id = aws_vpc.app_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_gateway[count.index].id
  }

  route {
    cidr_block = var.vpc_cidr_blocks
    gateway_id = "local"
  }

  tags = {
    Name = "${var.project_name}-private-route-table"
  }
}

resource "aws_route_table_association" "private_route_table_association" {
  count          = length(aws_subnet.private_subnet)
  subnet_id      = aws_subnet.private_subnet[count.index].id
  route_table_id = aws_route_table.private_route_table[count.index].id
}

# ------------------------------------------------------------------------------
# Isolated Private Subnets for RDS
#
# These subnets are fully isolated from the internet.
# They host the database instances.
# No NAT gateway is attached because the database does not require internet access.
# Each subnet is deployed in a separate Availability Zone for high availability.
# ------------------------------------------------------------------------------

resource "aws_subnet" "isolated_private_subnet" {
  count             = length(var.isolated_private_subnet_cidr_blocks)
  vpc_id            = aws_vpc.app_vpc.id
  cidr_block        = var.isolated_private_subnet_cidr_blocks[count.index]
  availability_zone = data.aws_availability_zones.regional_az.names[count.index]
  map_public_ip_on_launch = false

  tags = {
    Name = "isolated-private-subnet-${count.index + 1}"
  }
}

resource "aws_db_subnet_group" "isolated_private_subnet_group" {
  name       = "isolated-private-subnet-group"
  subnet_ids = aws_subnet.isolated_private_subnet[*].id

  tags = {
    Name = "isolated-private-subnet-group"
  }
}

resource "aws_eip" "nat_eip_az1" {
  tags = {
    Name = "NAT-IP-az1"
  }
}

resource "aws_eip" "nat_eip_az2" {
  tags = {
    Name = "NAT-IP-az2"
  }
}

resource "aws_eip" "nat_eip_az3" {
  tags = {
    Name = "NAT-IP-az3"
  }
}