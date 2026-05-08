data "aws_availability_zones" "available" {
    state = "available"
}

data "aws_ami" "Amazon_Linux" {
    most_recent = true
    owners      = ["amazon"]
    filter {
        name   = "name"
        values = ["amzn2-ami-hvm-*-x86_64-gp2"]
    }
}
