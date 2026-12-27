resource "random_password" "db_password" {
  length  = 24
  special = true
}

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_vpc" "day_8" {
  cidr_block           = "10.8.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "day-8-rds-vpc"
  }
}

resource "aws_subnet" "day_8" {
  count = 2

  vpc_id            = aws_vpc.day_8.id
  cidr_block        = cidrsubnet(aws_vpc.day_8.cidr_block, 8, count.index)
  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name = "day-8-rds-subnet-${count.index + 1}"
  }
}

resource "aws_db_subnet_group" "day_8" {
  name       = "day-8-rds-subnet-group"
  subnet_ids = aws_subnet.day_8[*].id

  tags = {
    Name = "day-8-rds-subnet-group"
  }
}

resource "aws_security_group" "day_8" {
  name        = "day-8-rds-sg"
  description = "Allow MySQL access from inside the Day 8 VPC"
  vpc_id      = aws_vpc.day_8.id

  ingress {
    description = "MySQL from VPC"
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.day_8.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "day-8-rds-sg"
  }
}

resource "aws_db_instance" "day_8" {
  identifier = "day-8-rds"

  engine         = "mysql"
  engine_version = "8.0"
  instance_class = "db.t3.micro"

  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = "day8db"
  username = "day8admin"
  password = random_password.db_password.result

  db_subnet_group_name   = aws_db_subnet_group.day_8.name
  vpc_security_group_ids = [aws_security_group.day_8.id]
  publicly_accessible    = false

  backup_retention_period = 0
  skip_final_snapshot     = true

  tags = {
    Name = "Day-8-RDS"
  }
}
