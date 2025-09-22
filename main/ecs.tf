# ECS Cluster
resource "aws_ecs_cluster" "this" {
  name = "test-ecs-cluster"
}

# ECS Security Group
resource "aws_security_group" "ecs_sg" {
  name        = "test-ecs-sg"
  description = "Security group for ECS tasks"
  vpc_id      = "vpc-08406e3200169e7c6"

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ECS Task Definition
resource "aws_ecs_task_definition" "app" {
  family                   = "test-ecs-taskdef"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.ecs_task_exec_role.arn
  task_role_arn            = aws_iam_role.ecs_task_exec_role.arn

  container_definitions = jsonencode([
    {
      name  = "test-container"
      image = "nginx:latest"
      # image = "${aws_ecr_repository.repo.repository_url}:latest"
      portMappings = [{
        containerPort = 80
        protocol      = "tcp"
      }]
      essential = true
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = "/ecs/test-ecs-app"
          awslogs-region        = "eu-west-1"
          awslogs-stream-prefix = "ecs"
        }
      }
    }
  ])
}

# ECS Service (CodeDeploy controlled)
resource "aws_ecs_service" "service" {
  name            = "test-ecs-service"
  cluster         = aws_ecs_cluster.this.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  deployment_controller {
    type = "CODE_DEPLOY"
  }

  network_configuration {
    subnets          = ["subnet-029a0e15e30c448a1", "subnet-0a06bf1fcb468058f", "subnet-0d626ac8e6a3a5dfe"]
    security_groups  = [aws_security_group.ecs_sg.id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.blue.arn
    container_name   = "test-container"
    container_port   = 80
  }

  depends_on = [aws_lb_listener.http]
}
