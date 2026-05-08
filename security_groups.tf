resource "aws_security_group" "ALB_SG" {
    name       = "ALB_SG"
    vpc_id     = aws_vpc.Project_VPC.id
    ingress {
        from_port   = 80
        to_port     = 80
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }
    egress {
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }
    tags = {
        Name = "ALB_SG"
    }
}

resource "aws_security_group" "EC2_SG" {
    name       = "EC2_SG"
    vpc_id     = aws_vpc.Project_VPC.id
    ingress {
        from_port   = 80
        to_port     = 80
        protocol    = "tcp"
        security_groups = [aws_security_group.ALB_SG.id]
    }
    egress {
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }
    tags = {
        Name = "EC2_SG"
    }
}

resource "aws_security_group" "RDS_SG" {
    name       = "RDS_SG"
    vpc_id     = aws_vpc.Project_VPC.id
    ingress {
        from_port   = 3306
        to_port     = 3306
        protocol    = "tcp"
        security_groups = [aws_security_group.EC2_SG.id]
    }
    tags = {
      Name = "RDS_SG" 
    }
}

resource "aws_security_group" "EFS_SG" {
    name      = "EFS_SG"
    vpc_id    = aws_vpc.Project_VPC.id
    ingress {
        from_port   = 2049
        to_port     = 2049
        protocol    = "tcp"
        security_groups = [aws_security_group.EC2_SG.id]
    }
    tags = {
      Name = "EFS_SG" 
    } 
}