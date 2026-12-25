# Before you should create s3 bucket manually

terraform {
    backend  "s3" {
      bucket = "pankajj-s3-demo-bucket"       # S3 bucket name
      key    = "terraform.tfstate"            # terraform statefile
      region = "us-east-1"                    # region where your s3 bucket will create 
    }

}