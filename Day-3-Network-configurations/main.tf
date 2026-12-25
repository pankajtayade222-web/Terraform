# create vpc
resource "aws_vpc" "name" {
    cidr_block = "10.0.0.0/16"  

    tags = {
        Name = "dev"
    }
}

# create subnet-1
resource "aws_subnet" "ex-1" {
    vpc_id = aws_vpc.name.id
    availability_zone = "us-east-1a"
    cidr_block = "10.0.0.0/24"

    tags = {
        Name = "dev-subnet-1"
    }
}

# create subnet-2
resource "aws_subnet" "ex-2" {
    vpc_id = aws_vpc.name.id
    availability_zone = "us-east-1b"
    cidr_block = "10.0.1.0/24"

    tags = {
        Name = "dev-subnet-2"
    }
}

# create internet gateway
resource "aws_internet_gateway" "my-igw" {
    vpc_id = aws_vpc.name.id
}

# create public route table 
resource "aws_route_table" "my-rt" {
    vpc_id = aws_vpc.name.id
    
    # create rout table to internet gateway/ edit route table to internet gateway
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.my-igw.id
    }
}

# creation of rout table asssociation to subnet-1
resource  "aws_route_table_association" "my-rt" {
    route_table_id = aws_route_table.my-rt.id
    subnet_id = aws_subnet.ex-1.id
}


# create elastic IP for nat gateway
resource "aws_eip" "my-eip" {
    domain = "vpc"
}

# create nat gateway
resource "aws_nat_gateway" "my-nat" {
    allocation_id = aws_eip.my-eip.id
    subnet_id     = aws_subnet.ex-2.id
}

# create private route table 
resource "aws_route_table" "my-prvt-rt" {
    vpc_id = aws_vpc.name.id

    route {
        cidr_block     = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.my-nat.id
    }
}

# associate private route table with subnet-2
resource "aws_route_table_association" "my-prvt-rt" {
    route_table_id = aws_route_table.my-prvt-rt.id
    subnet_id      = aws_subnet.ex-2.id
}

# create security group
resource "aws_security_group" "sg-1" {
    vpc_id = aws_vpc.name.id
    name = "my-sg-1"
    description = "allow ssh and http port"

    ingress {
        from_port = 22
        to_port   = 22
        protocol  = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    ingress {
        from_port = 80
        to_port   = 80
        protocol  = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    egress {
        from_port = 0
        to_port   = 0
        protocol  = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }
}

# create instance / server
resource "aws_instance" "Bastion" {
    ami = "ami-03bb220679d2049ac"
    instance_type = "t3.micro"
    subnet_id = aws_subnet.ex-1.id
    vpc_security_group_ids = [aws_security_group.sg-1.id]

}