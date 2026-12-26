resource "aws_vpc" "name" {
    cidr_block = "10.0.0.0/16"

    tags = {
        Name = "dev"
    } 
} 

resource "aws_subnet" "name" {
    cidr_block = "10.0.0.0/24"
    vpc_id = aws_vpc.name.id

    tags = {
        Name = "dev-subnet-1"
    }
  
}

resource "aws_s3_bucket" "name" {
    bucket = "abc-def-bucket-2"
  
}

resource "aws_s3_bucket" "name-1" {
    bucket = "baw-def-bucket-3"
  
}

resource "aws_s3_bucket" "name-1" {
    bucket = "aaa-bbb-bucket-4"
  
}