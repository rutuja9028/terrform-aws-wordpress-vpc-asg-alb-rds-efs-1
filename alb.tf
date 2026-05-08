resource "aws_lb" "Project_ALB" {
    internal = false
    load_balancer_type = "application"
    subnets = aws_subnet.Public_subnet[*].id
    security_groups = [aws_security_group.ALB_SG.id]
}

resource "aws_lb_target_group" "Project_ALB_Target_Group" {
    name     = "project-alb-tg"
    port     = 80
    protocol = "HTTP"
    vpc_id   = aws_vpc.Project_VPC.id
    target_type = "instance"
    health_check {
        path                = "/index.php"
        protocol            = "HTTP"
        matcher             = "200-399"
        interval            = 30
        timeout             = 5
        healthy_threshold   = 2
        unhealthy_threshold = 5
    }
}

resource "aws_lb_listener" "Project_ALB_Listener" {
    load_balancer_arn = aws_lb.Project_ALB.arn
    port              = "80"
    protocol          = "HTTP"

    default_action {
        type             = "forward"
        target_group_arn = aws_lb_target_group.Project_ALB_Target_Group.arn
    }
  
}
