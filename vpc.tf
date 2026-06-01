resource "aws_vpc" "main" {
  cidr_block       = var.vpc_cidr
  instance_tenancy = "default"
  enable_dns_hostnames = true

  tags = {
    Name = local.common_name_suffix
    project = local.project
    environment = local.environment
    Terraform = true
  }  
        
}

# internet gatway

# IGW
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = local.common_name_suffix
    project = local.project
    environment = local.environment
    Terraform = true
  }
  
}

#public subnet

resource "aws_subnet" "public" {
  count = length(var.public_subnet_cidrs)
  vpc_id     = aws_vpc.main.id
  cidr_block = var.public_subnet_cidrs[count.index]
  availability_zone = local.az_names[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "${local.common_name_suffix}-public-${local.az_names[count.index]}"
    project = local.project
    environment = local.environment
    Terraform = true
  }
}

#private subnet

resource "aws_subnet" "private" {
  count = length(var.private_subnet_cidrs)
  vpc_id     = aws_vpc.main.id
  cidr_block = var.private_subnet_cidrs[count.index]
  availability_zone = local.az_names[count.index]
  map_public_ip_on_launch = false

  tags = {
    Name = "${local.common_name_suffix}-private-${local.az_names[count.index]}"
    project = local.project
    environment = local.environment
    Terraform = true
  }
}

#database subnet(private)

resource "aws_subnet" "database" {
  count = length(var.database_subnet_cidrs)
  vpc_id     = aws_vpc.main.id
  cidr_block = var.database_subnet_cidrs[count.index]
  availability_zone = local.az_names[count.index]
  map_public_ip_on_launch = false

  tags = {
    Name = "${local.common_name_suffix}-database-${local.az_names[count.index]}"
    project = local.project
    environment = local.environment
    Terraform = true
  }
}




# Public Route Table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${local.common_name_suffix}-public"
    project = local.project
    environment = local.environment
    Terraform = true
  }
}

# Private Route Table
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${local.common_name_suffix}-private"
    project = local.project
    environment = local.environment
    Terraform = true
  }
}

# Private Route Table
resource "aws_route_table" "database" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${local.common_name_suffix}-database"
    project = local.project
    environment = local.environment
    Terraform = true
  }
}

#public route
resource "aws_route" "public" {
  route_table_id            = aws_route_table.public.id
  destination_cidr_block    = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.main.id
}

# for NAT gateway need to create elastic ip

resource "aws_eip" "nat" {
  domain   = "vpc"

  tags = {
    Name = "${local.common_name_suffix}-nat"
    project = local.project
    environment = local.environment
    Terraform = true
  }
}

# NAT gateway(need to create nat in public subnet )
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id

  tags = {
    Name = "${local.common_name_suffix}"
    project = local.project
    environment = local.environment
    Terraform = true
  }
  depends_on = [ aws_internet_gateway.main ]
}

#private route
resource "aws_route" "private" {
  route_table_id            = aws_route_table.private.id
  destination_cidr_block    = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.nat.id
}

# Database route 
resource "aws_route" "database" {
  route_table_id            = aws_route_table.database.id
  destination_cidr_block    = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.nat.id
}

#rout table and subnet assiociations

resource "aws_route_table_association" "public" {
  count = length(var.public_subnet_cidrs)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
  count = length(var.private_subnet_cidrs)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "database" {
  count = length(var.database_subnet_cidrs)
  subnet_id      = aws_subnet.database[count.index].id
  route_table_id = aws_route_table.database.id
}


