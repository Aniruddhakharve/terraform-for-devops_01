terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}
#key value pair
resource "aws_key_pair" "deployer" {
  key_name   = "terraform-key"
  public_key = file("/home/ubuntu/terraform.pub")
}
##  Fetch your existing Default VPC
resource "aws_default_vpc" "default" {
}
## Create Security Group  with SSH and HTTP open
resource "aws_security_group" "my_security_group" {
  name        = "terraform-sg"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = aws_default_vpc.default.id #interpolation
}

resource "aws_vpc_security_group_ingress_rule" "allow_http" {
  security_group_id = aws_security_group.my_security_group.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}


resource "aws_vpc_security_group_ingress_rule" "allow_ssh" {
  security_group_id = aws_security_group.my_security_group.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}


resource "aws_vpc_security_group_egress_rule" "allow_all_outbound_traffic" {
  security_group_id = aws_security_group.my_security_group.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}


resource "aws_instance" "web_server" {
  count                  = 3
  ami                    = "ami-02254f23edf01d2b6"
  instance_type          = "t3.micro"
  key_name               = aws_key_pair.deployer.key_name
  vpc_security_group_ids = [aws_security_group.my_security_group.id]

  root_block_device {

    volume_size = 10
    volume_type = "gp3"

  }

  tags = {
    Name = "julab"
  }

}
# Manage EC2 Instance State
resource "aws_ec2_instance_state" "web_server_state" {
  for_each = {
    web1 = aws_instance.web_server[0].id
    web2 = aws_instance.web_server[1].id
    web3 = aws_instance.web_server[2].id
  }

  instance_id = each.value
  state       = "stopped"
}
output "instance_id" {
  value = aws_instance.web_server[*].id
}

output "public_ip" {
  value = aws_instance.web_server[*].public_ip
}
