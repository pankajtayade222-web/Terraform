# create a vpc-1
resource "aws_vpc" "dev" {
cidr_block = var.cidr

tags = {
  Name = var.name
 }
}


# create a vpc-2
resource "aws_vpc" "name" {
cidr_block = var.cidr

tags = {
  Name = "test"
 }
}


# create a subnet-1
resource "aws_subnet" "example" {
  vpc_id = aws_vpc.name.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "subnet-1"
  }
}

# create a subnet-2
resource "aws_subnet" "example-2" {
  vpc_id = aws_vpc.dev.id
  cidr_block = "10.0.2.0/24"
  tags = {
    Name = "subnet-2"
  }
}

# resource "aws_vpc" "name" {
#   cidr_block = "10.0.0.0/16"

#   tags = {
#     Name = "my-vpc"
#   }
# }



## output.tf ##
# output "privateIp" {
#   value = aws_instance.dev.private_ip

#}