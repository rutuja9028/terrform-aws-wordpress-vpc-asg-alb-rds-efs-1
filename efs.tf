resource "aws_efs_file_system" "Project_efs" {
    encrypted = true
    tags = {
        Name = "Project_EFS"
    }
}

resource "aws_efs_mount_target" "efs_Mount_Target" {
    count           = length(aws_subnet.Private_subnet)
    file_system_id  = aws_efs_file_system.Project_efs.id
    subnet_id       = aws_subnet.Private_subnet[count.index].id
    security_groups = [aws_security_group.EFS_SG.id]
}

