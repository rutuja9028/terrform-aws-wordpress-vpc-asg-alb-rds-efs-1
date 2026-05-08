resource "aws_launch_template" "Project_template" {

  name_prefix   = "Project-LT-"
  image_id      = data.aws_ami.Amazon_Linux.id
  instance_type = "t3.micro"

  vpc_security_group_ids = [
    aws_security_group.EC2_SG.id
  ]

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    efs_id      = aws_efs_file_system.Project_efs.id
    db_endpoint = aws_db_instance.Project_RDS.address
    db_password = var.db_password
  }))

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "Project_Instance"
    }
  }
}

resource "aws_autoscaling_group" "Project_ASG" {

  desired_capacity = 2
  max_size         = 3
  min_size         = 1

  vpc_zone_identifier = aws_subnet.Private_subnet[*].id

  target_group_arns = [
    aws_lb_target_group.Project_ALB_Target_Group.arn
  ]

  health_check_type         = "EC2"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.Project_template.id
    version = "$Latest"
  }

  depends_on = [
    aws_db_instance.Project_RDS,
    aws_efs_mount_target.efs_Mount_Target
  ]

  tag {
    key                 = "Name"
    value               = "Project_ASG_Instance"
    propagate_at_launch = true
  }
}