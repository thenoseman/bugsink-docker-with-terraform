resource "aws_cloudwatch_log_group" "cluster" {
  name              = "/bugsink/cluster"
  retention_in_days = 5
}

resource "aws_ecs_cluster" "bugsink" {
  name = "bugsink"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }

  configuration {
    execute_command_configuration {
      logging = "OVERRIDE"

      log_configuration {
        cloud_watch_log_group_name = aws_cloudwatch_log_group.cluster.name
      }
    }
  }
}

resource "aws_ecs_service" "bugsink" {
  name            = "bugsink"
  cluster         = aws_ecs_cluster.bugsink.id
  desired_count   = 1
  task_definition = aws_ecs_task_definition.bugsink.arn
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = data.aws_subnets.default.ids
    assign_public_ip = true # to pull images without the VPC endpoint hassle
  }

  force_new_deployment = true

  load_balancer {
    target_group_arn = aws_lb_target_group.bugsink.arn
    container_name   = "bugsink"
    container_port   = var.bugsink_port
  }
}

resource "aws_ecs_task_definition" "bugsink" {
  family                   = "bugsink"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 1024
  memory                   = 2048
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn
  task_role_arn            = aws_iam_role.ecs_task_execution_role.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "ARM64"
  }

  container_definitions = jsonencode([
    {
      name      = "bugsink"
      image     = "${aws_ecr_repository.bugsink.repository_url}:${var.bugsink_docker_image_tag}"
      essential = true
      portMappings = [
        {
          containerPort = var.bugsink_port
          hostPort      = var.bugsink_port
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"  = "ecs",
          "awslogs-region" = "eu-central-1",
          "awslogs-create-group" : "true",
          "awslogs-stream-prefix" = "bugsink"
        }
      }

      healthCheck = {
        command     = ["CMD-SHELL", "python -c 'import requests; requests.get(\"http://localhost:${var.bugsink_port}/?healthcheck\").raise_for_status()' || exit 1"]
        timeout     = 60
        retries     = 5
        startPeriod = 120
      }

      environment = [
        {
          name  = "ALLOWED_HOSTS",
          value = "*"
        },
        {
          name  = "SECRET_KEY"
          value = random_string.secret_key.result
        },
        {
          name  = "CREATE_SUPERUSER"
          value = "admin:${random_string.admin_password.result}"
        },
        {
          name  = "BASE_URL"
          value = local.bugsink_url
        },
        {
          name  = "PORT"
          value = tostring(var.bugsink_port)
        },
        {
          name  = "BEHIND_HTTPS_PROXY"
          value = "False"
        },
        {
          name  = "PHONEHOME"
          value = "False"
        },
        {
          name  = "SINGLE_USER"
          value = "True"
        },
        {
          name  = "SITE_TITLE"
          value = "Bugsink on AWS ECS"
        },
        {
          name  = "TIMEZONE"
          value = var.bugsink_timezone
        },
      ]
    }
  ])
}

resource "random_string" "secret_key" {
  length  = 50
  special = false
}

resource "random_string" "admin_password" {
  length  = 32
  special = false
}
