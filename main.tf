# To create the ec2 instance with own vpc 

# 1. VPC
resource "aws_vpc" "vpc1" {
  cidr_block = "10.0.0.0/16"

tags = {
    Name       =  var.vpc_name
    Managed_by =  var.managed_by
    }
}

# 2. Internet Gateway

resource "aws_internet_gateway" "igw1" {
  vpc_id = aws_vpc.vpc1.id

  tags = {
    Name       =  var.vpc_name
    Managed_by =  var.managed_by
  }
}

# 3. Public Subnet 1
resource "aws_subnet" "public_subnet1" {
  vpc_id     = aws_vpc.vpc1.id
  cidr_block = "10.0.1.0/24"

  map_public_ip_on_launch = true  

  tags = {
    Name       = var.vpc_name
    Managed_by = var.managed_by
  }
}
# 4. Private Subnet 1

resource "aws_subnet" "private_subnet1" {
  vpc_id     = aws_vpc.vpc1.id
  cidr_block = "10.0.2.0/24"

  tags = {
    Name       = var.vpc_name
    Managed_by = var.managed_by
  }
}


# 5. Public RT 1

resource "aws_route_table" "public_rt1" {
  vpc_id = aws_vpc.vpc1.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw1.id
  }

  tags = {
    Name       = var.vpc_name
    Managed_by = var.managed_by
  }
}
# 6. Private RT 1

resource "aws_route_table" "private_rt1" {
  vpc_id = aws_vpc.vpc1.id

  tags = {
    Name       = var.vpc_name
    Managed_by = var.managed_by
  }
}


# 7. Public subnet 1 association
resource "aws_route_table_association" "publicsubnet1_rt1" {
  subnet_id      = aws_subnet.public_subnet1.id
  route_table_id = aws_route_table.public_rt1.id
}

# 8. Private Subnet 1 association

resource "aws_route_table_association" "privatesubnet1_rt1" {
  subnet_id      = aws_subnet.private_subnet1.id
  route_table_id = aws_route_table.private_rt1.id
}



# 9. Security Group 1

resource "aws_security_group" "sg1" {
  name = var.vpc_name
  vpc_id = aws_vpc.vpc1.id

# Allow SSH
ingress {
  from_port   = 22
  to_port     = 22
  protocol    = "tcp"
  cidr_blocks = ["0.0.0.0/0"] 
}

  # Allow HTTPS
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

# Allow HTTP
ingress {
  from_port   = 80
  to_port     = 80
  protocol    = "tcp"
  cidr_blocks = ["0.0.0.0/0"]
}
  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }



  tags = {
    Name       = var.vpc_name
    Managed_by = var.managed_by
  }
}

# 10. Ec2 - web1
resource "aws_instance" "ec2" {
  ami                         = var.ami
  instance_type               = var.my_instance_type
  subnet_id                   = aws_subnet.public_subnet1.id
  key_name                    = var.key_name
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.sg1.id]

  user_data = <<-EOF
              #!/bin/bash
              sudo apt update -y
              sudo apt install nginx -y
              sudo systemctl enable nginx
              sudo systemctl start nginx
              sudo systemctl status nginx
              echo "<h1>Welcome to Nginx on Terraform EC2</h1>" > /var/www/html/index.html
              EOF

  tags = {
    Name       = "webapp-linux"
    Managed_by = var.managed_by
  }
}


# #!/bin/bash
# sudo apt update -y
# sudo apt install nginx -y
# sudo systemctl enable nginx
# sudo systemctl start nginx
# sudo systemctl status nginx