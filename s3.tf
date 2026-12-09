terraform {
  required_providers {
    aws = {
            source  = "hashicorp/aws"
            version = "6.75.0"
           }
       }
      }
provider "aws" {
  region = "ap-south-1" # Mumbai region (change if needed)
              }

resource "aws_s3_bucket" "example_bucket" {
  bucket = "why-not-this-bucket"

  tags = {
    Name        = "My_website_bucket"
  }
}
