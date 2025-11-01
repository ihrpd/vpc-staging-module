resource "aws_vpc" "this" {
  region     = var.region
  cidr_block = var.vpc_cidr_block
}

resource "aws_internet_gateway" "internet_gateway" {
  vpc_id = aws_vpc.this.id
}

resource "aws_subnet" "public" {
  count      = local.public_subnet_count
  vpc_id     = aws_vpc.this.id
  cidr_block = var.public_subnet_cidr_blocks[count.index]
  # The first 2 subnets go to the first AZ, the next 2 to the second AZ, etc.
  availability_zone = var.availability_zones[floor(count.index / local.public_subnets_per_az)]
}

resource "aws_eip" "nat" {
  count      = local.availability_zone_count
  depends_on = [aws_internet_gateway.internet_gateway]
}

resource "aws_nat_gateway" "nat_gateway" {
  count         = local.availability_zone_count
  allocation_id = aws_eip.nat[count.index].id
  # We only want one NAT gateway per AZ, so we use the first public subnet in each AZ
  subnet_id = aws_subnet.public[count.index * local.public_subnets_per_az].id
}

resource "aws_subnet" "private" {
  count      = local.private_subnet_count
  vpc_id     = aws_vpc.this.id
  cidr_block = var.private_subnet_cidr_blocks[count.index]
  # The first 2 subnets go to the first AZ, the next 2 to the second AZ, etc.
  availability_zone = var.availability_zones[floor(count.index / local.private_subnets_per_az)]
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.internet_gateway.id
}

resource "aws_route_table_association" "public" {
  count          = local.public_subnet_count
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private" {
  count  = local.private_subnet_count
  vpc_id = aws_vpc.this.id
}

resource "aws_route" "private_to_nat" {
  count                  = local.private_subnet_count
  route_table_id         = aws_route_table.private[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  # Map private subnets to the NAT gateway in the same AZ.
  nat_gateway_id = aws_nat_gateway.nat_gateway[floor(count.index / local.private_subnets_per_az)].id
}

resource "aws_route_table_association" "private" {
  count = local.private_subnet_count

  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}

# VPC Endpoints
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"
  # Collect the IDs of the private route tables
  route_table_ids = [for route in aws_route_table.private : route.id]
}

resource "aws_vpc_endpoint" "ssm" {
  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${var.region}.ssm"
  vpc_endpoint_type = "Interface"
  # Choose one private subnet per AZ (the first private subnet in each AZ)
  subnet_ids         = [for az_index in range(local.availability_zone_count) : aws_subnet.private[az_index * local.private_subnets_per_az].id]
  security_group_ids = var.endpoint_security_group_ids
}
