resource "aws_db_subnet_group" "Project_DB_Subnet_Group" {
    name       = "project-db-subnet-group"
    subnet_ids = aws_subnet.Private_subnet[*].id
    tags = {
        Name = "Project_DB_Subnet_Group"
    }
}


variable "db_password" {
    description = "RDS master password (8–41 chars, printable ASCII; no spaces, /, @, \")"
    type        = string
    sensitive   = true
}

resource "aws_db_instance" "Project_RDS" {
    identifier              = "project-db-1"
    engine                  = "mysql"
    engine_version          = "8.0"
    instance_class          = "db.t3.micro"
    allocated_storage       = 20
    db_name                 = "wordpress_db"
    username                = "admin"
    password                = var.db_password
    db_subnet_group_name    = aws_db_subnet_group.Project_DB_Subnet_Group.name
    vpc_security_group_ids  = [aws_security_group.RDS_SG.id]
    skip_final_snapshot     = true
    publicly_accessible     = false
    tags = {
        Name = "Project_RDS_Instance"
    }
}