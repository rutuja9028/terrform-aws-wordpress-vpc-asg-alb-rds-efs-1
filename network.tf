resource "aws_vpc" "Project_VPC" {
  cidr_block = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support = true
  tags = {
    Name = "Project_VPC"
  }  
}

resource "aws_subnet" "Public_subnet" {
  count             = 2  
  vpc_id            = aws_vpc.Project_VPC.id
  map_public_ip_on_launch = true
  cidr_block        = "10.0.${count.index+1}.0/24"
  availability_zone = data.aws_availability_zones.available.names[count.index]
  tags = {
    Name = "Public_subnet_${count.index+1}"
  }
}

resource "aws_subnet" "Private_subnet" {
  count             = 2
  vpc_id            = aws_vpc.Project_VPC.id
  cidr_block        = "10.0.${count.index+10}.0/24"
  availability_zone = data.aws_availability_zones.available.names[count.index]
  tags = {
    Name = "Private_subnet_${count.index+1}"
  }
}

resource "aws_internet_gateway" "Project_IGW" {
  vpc_id = aws_vpc.Project_VPC.id
  tags = {
    Name = "Project_IGW"
  }
}

resource "aws_eip" "Project_eip" {
    count = length(aws_subnet.Public_subnet)
    domain = "vpc"
}

resource "aws_nat_gateway" "Project_NAT" {  
    count         = length(aws_subnet.Public_subnet)
    allocation_id = aws_eip.Project_eip[count.index].id
    subnet_id     = aws_subnet.Public_subnet[count.index].id
    tags = {
        Name = "Project_NAT${count.index+1}"
    }
}

resource "aws_route_table" "Public_RT" {
    vpc_id = aws_vpc.Project_VPC.id
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.Project_IGW.id
    }
    tags = {
        Name = "Public_RT"
    }
}

resource "aws_route_table_association" "Public_association" {
    count         = length(aws_subnet.Public_subnet)
    subnet_id      = aws_subnet.Public_subnet[count.index].id
    route_table_id = aws_route_table.Public_RT.id

}

resource "aws_route_table" "Private_RT" {
    count = length(aws_subnet.Private_subnet)
    vpc_id = aws_vpc.Project_VPC.id
    route {
        cidr_block = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.Project_NAT[count.index].id
    }
    tags = {
        Name = "Private_RT${count.index+1}"
    }
}

resource "aws_route_table_association" "Private_association" {
    count         = length(aws_subnet.Private_subnet)
    subnet_id      = aws_subnet.Private_subnet[count.index].id
    route_table_id = aws_route_table.Private_RT[count.index].id
}