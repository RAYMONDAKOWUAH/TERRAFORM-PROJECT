# 1. VPC
resource "aws_vpc" "prod_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  tags = {
    Name = "Prod-VPC"
  }
}

# 2. Public Subnets
resource "aws_subnet" "prod_pub_sub1" {
  vpc_id            = aws_vpc.prod_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "eu-west-2a"
  map_public_ip_on_launch = true
  tags = {
    Name = "Prod-pub-sub1"
  }
}

resource "aws_subnet" "prod_pub_sub2" {
  vpc_id            = aws_vpc.prod_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "eu-west-2b"
  map_public_ip_on_launch = true
  tags = {
    Name = "Prod-pub-sub2"
  }
}

# 3. Private Subnets
resource "aws_subnet" "prod_priv_sub1" {
  vpc_id            = aws_vpc.prod_vpc.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "eu-west-2a"
  tags = {
    Name = "Prod-priv-sub1"
  }
}

resource "aws_subnet" "prod_priv_sub2" {
  vpc_id            = aws_vpc.prod_vpc.id
  cidr_block        = "10.0.4.0/24"
  availability_zone = "eu-west-2b"
  tags = {
    Name = "Prod-priv-sub2"
  }
}

# 4. Internet Gateway
resource "aws_internet_gateway" "prod_igw" {
  vpc_id = aws_vpc.prod_vpc.id
  tags = {
    Name = "Prod-igw"
  }
}

# 5. Elastic IP for NAT Gateway
resource "aws_eip" "nat_eip" {
}

# 6. NAT Gateway
resource "aws_nat_gateway" "prod_nat_gateway" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.prod_pub_sub1.id
  tags = {
    Name = "Prod-Nat-gateway"
  }
  depends_on = [aws_internet_gateway.prod_igw]
}

# 7. Public Route Table
resource "aws_route_table" "prod_pub_route_table" {
  vpc_id = aws_vpc.prod_vpc.id
  tags = {
    Name = "Prod-pub-route-table"
  }
}

# Public route to Internet Gateway
resource "aws_route" "prod_pub_internet_route" {
  route_table_id         = aws_route_table.prod_pub_route_table.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.prod_igw.id
}

# 8. Private Route Table
resource "aws_route_table" "prod_priv_route_table" {
  vpc_id = aws_vpc.prod_vpc.id
  tags = {
    Name = "Prod-priv-route-table"
  }
}

# Private route to NAT Gateway
resource "aws_route" "prod_nat_route" {
  route_table_id         = aws_route_table.prod_priv_route_table.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.prod_nat_gateway.id
}

# 9. Associate Public Subnets with Public Route Table
resource "aws_route_table_association" "pub_subnet1_association" {
  subnet_id      = aws_subnet.prod_pub_sub1.id
  route_table_id = aws_route_table.prod_pub_route_table.id
}

resource "aws_route_table_association" "pub_subnet2_association" {
  subnet_id      = aws_subnet.prod_pub_sub2.id
  route_table_id = aws_route_table.prod_pub_route_table.id
}

# 10. Associate Private Subnets with Private Route Table
resource "aws_route_table_association" "priv_subnet1_association" {
  subnet_id      = aws_subnet.prod_priv_sub1.id
  route_table_id = aws_route_table.prod_priv_route_table.id
}

resource "aws_route_table_association" "priv_subnet2_association" {
  subnet_id      = aws_subnet.prod_priv_sub2.id
  route_table_id = aws_route_table.prod_priv_route_table.id
}
