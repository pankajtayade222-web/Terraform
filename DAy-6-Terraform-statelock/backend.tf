terraform {
  backend "s3" {
    bucket = "my-s3-you-bucket"
    key = "terraform.tfstate"
    region = "us-east-2"
  }
}