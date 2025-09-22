# ALB Security Group
resource "aws_security_group" "alb_sg" {
  name        = "test-alb-sg"
  description = "Security group for ALB"
  vpc_id      = "vpc-08406e3200169e7c6"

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
}

# Application Load Balancer
resource "aws_lb" "app_alb" {
  name               = "test-alb"
  internal           = false
  load_balancer_type = "application"
  subnets            = ["subnet-029a0e15e30c448a1", "subnet-0a06bf1fcb468058f", "subnet-0d626ac8e6a3a5dfe"]
  security_groups    = [aws_security_group.alb_sg.id]
}

# Target Groups
resource "aws_lb_target_group" "blue" {
  name        = "test-blue-tg"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = "vpc-08406e3200169e7c6"
  target_type = "ip"

  health_check {
    path     = "/"
    protocol = "HTTP"
    matcher  = "200-399"
  }
}

resource "aws_lb_target_group" "green" {
  name        = "test-green-tg"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = "vpc-08406e3200169e7c6"
  target_type = "ip"

  health_check {
    path     = "/"
    protocol = "HTTP"
    matcher  = "200-399"
  }
}

# Listener
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.blue.arn
  }

  lifecycle {
    ignore_changes = [default_action]
  }
}
