#provider.tf
provider "aws" {
  region = "ap-southeast-1" # Singapore
}

#variable.tf
variable "instance_type" {
  default = "t2.micro"
}

# variable "key_name" {
#   description = "Your EC2 key pair name"
#}



#ec2.tf 
resource "aws_instance" "ec2" {
  ami           = "ami-0df7a207adb9748c7" # Amazon Linux 2023 (check latest if needed)
  instance_type = var.instance_type
#  key_name      = var.key_name
subnet_id = "subnet-048a1bb9312e319aa"
vpc_security_group_ids = [aws_security_group.ec2_sg.id]
  associate_public_ip_address = true

  tags = {
    Name = "arista-tf-ec2"
  }
}

# security_group.tf
resource "aws_security_group" "ec2_sg" {
  name        = "arista-ec2-sg"
  description = "Security group for arista EC2"
  vpc_id      = data.aws_subnet.selected.vpc_id

  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Consider restricting to your IP
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "arista-tf-sg"
  }
}

# Add data source to get VPC ID from subnet
data "aws_subnet" "selected" {
  id = "subnet-048a1bb9312e319aa"
}

#ebs.tf
#we bind the EBS AZ to the EC2 AZ dynamically.
resource "aws_ebs_volume" "ebs" {
  availability_zone = aws_instance.ec2.availability_zone
  size              = 1
  type              = "gp3"

  tags = {
    Name = "arista-tf-ebs-volume"
  }
}

resource "aws_volume_attachment" "ebs_attach" {
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.ebs.id
  instance_id = aws_instance.ec2.id
}

#availability_zone = aws_instance.ec2.availability_zone

#outputs.tf
output "instance_id" {
  value = aws_instance.ec2.id
}

output "ebs_volume_id" {
  value = aws_ebs_volume.ebs.id
}