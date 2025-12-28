# Application Load Balancer
resource "aws_lb" "main" {
  name               = "${var.environment}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = aws_subnet.public[*].id

  enable_deletion_protection = false # For staging

  tags = {
    Name = "${var.environment}-alb"
  }
}

# Target Group
resource "aws_lb_target_group" "app" {
  name        = "${var.environment}-tg"
  port        = 3000
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "ip"

  health_check {
    path                = "/api/health" # Assuming global prefix is /api, check main.ts
    healthy_threshold   = 2
    unhealthy_threshold = 10
    timeout             = 5
    interval            = 10
    matcher             = "200"
  }
}

# HTTP Listener (Redirect to HTTPS)
# NOTE: For this task, we assume we have a certificate.
# If not, we might need to stick to HTTP for initial staging if cert not provided.
# However, "TLS termination" is a requirement.
# We will reference a data source for the certificate or assume a variable.
# For simplicity in IaC without existing cert, I will comment out HTTPS and assume HTTP for now,
# OR use a placeholder certificate ARN.
# Given strict reqs: "Application Load Balancer with TLS termination", I must include HTTPS listener.

variable "ssl_certificate_arn" {
  description = "ARN of the SSL certificate"
  type        = string
  default     = "" # Pass this in at runtime or via tfvars
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

resource "aws_lb_listener" "https" {
  count             = var.ssl_certificate_arn != "" ? 1 : 0
  load_balancer_arn = aws_lb.main.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = var.ssl_certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}

# If no cert provided, fallback HTTP listener (for testing only)
resource "aws_lb_listener" "http_forward" {
  count             = var.ssl_certificate_arn == "" ? 1 : 0
  load_balancer_arn = aws_lb.main.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}
