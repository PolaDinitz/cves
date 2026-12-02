terraform {
  required_providers { aws = { source = "hashicorp/aws", version = "~> 3.0" } }
}
provider "aws" { region = "us-east-1" }

resource "aws_s3_bucket" "public_a" {
  bucket = "vcsexc-demo-public-a"
  acl    = "public-read"
}

resource "aws_s3_bucket" "public_b" {
  bucket = "vcsexc-demo-public-b"
  acl    = "public-read"
}

resource "aws_security_group" "open_ssh" {
  name = "vcsexc-open-ssh"
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
