##############################################################
# IAM ROLES — Least-privilege per tier
##############################################################

# --- Web Tier IAM Role ---
resource "aws_iam_role" "web_role" {
  name = "${var.project_name}-web-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })

  tags = {
    Name    = "${var.project_name}-web-role"
    Tier    = "Web"
    Project = var.project_name
  }
}

resource "aws_iam_role_policy" "web_policy" {
  name = "${var.project_name}-web-policy"
  role = aws_iam_role.web_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject"]
        Resource = "arn:aws:s3:::${var.project_name}-assets/*"
      },
      {
        Effect   = "Allow"
        Action   = ["cloudwatch:PutMetricData", "logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "web_profile" {
  name = "${var.project_name}-web-profile"
  role = aws_iam_role.web_role.name
}

# --- App Tier IAM Role ---
resource "aws_iam_role" "app_role" {
  name = "${var.project_name}-app-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })

  tags = {
    Name    = "${var.project_name}-app-role"
    Tier    = "App"
    Project = var.project_name
  }
}

resource "aws_iam_role_policy" "app_policy" {
  name = "${var.project_name}-app-policy"
  role = aws_iam_role.app_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["secretsmanager:GetSecretValue"]
        Resource = "arn:aws:secretsmanager:${var.aws_region}:*:secret:${var.project_name}/*"
      },
      {
        Effect   = "Allow"
        Action   = ["cloudwatch:PutMetricData", "logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "app_profile" {
  name = "${var.project_name}-app-profile"
  role = aws_iam_role.app_role.name
}

# --- DB Tier IAM Role ---
resource "aws_iam_role" "db_role" {
  name = "${var.project_name}-db-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })

  tags = {
    Name    = "${var.project_name}-db-role"
    Tier    = "DB"
    Project = var.project_name
  }
}

resource "aws_iam_role_policy" "db_policy" {
  name = "${var.project_name}-db-policy"
  role = aws_iam_role.db_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "db_profile" {
  name = "${var.project_name}-db-profile"
  role = aws_iam_role.db_role.name
}

##############################################################
# EC2 INSTANCES — 2 per tier across 2 AZs = 6 total
##############################################################

# --- Web Tier EC2 (AZ-a) ---
resource "aws_instance" "web_az1" {
  ami                    = var.ami_id
  instance_type          = var.web_instance_type
  subnet_id              = aws_subnet.web_az1.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.web_profile.name

  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
    echo "<h1>Web Server - AZ1 - ${var.project_name}</h1>" > /var/www/html/index.html
  EOF
  )

  tags = {
    Name    = "${var.project_name}-web-ec2-az1"
    Tier    = "Web"
    AZ      = "${var.aws_region}a"
    Project = var.project_name
  }
}

# --- Web Tier EC2 (AZ-b) ---
resource "aws_instance" "web_az2" {
  ami                    = var.ami_id
  instance_type          = var.web_instance_type
  subnet_id              = aws_subnet.web_az2.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.web_profile.name

  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
    echo "<h1>Web Server - AZ2 - ${var.project_name}</h1>" > /var/www/html/index.html
  EOF
  )

  tags = {
    Name    = "${var.project_name}-web-ec2-az2"
    Tier    = "Web"
    AZ      = "${var.aws_region}b"
    Project = var.project_name
  }
}

# --- App Tier EC2 (AZ-a) ---
resource "aws_instance" "app_az1" {
  ami                    = var.ami_id
  instance_type          = var.app_instance_type
  subnet_id              = aws_subnet.app_az1.id
  vpc_security_group_ids = [aws_security_group.app_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.app_profile.name

  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum update -y
    yum install -y python3
    cat <<PYEOF > /home/ec2-user/app.py
import http.server, socketserver
class Handler(http.server.SimpleHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b"App Server AZ1 OK")
with socketserver.TCPServer(("", 8080), Handler) as httpd:
    httpd.serve_forever()
PYEOF
    nohup python3 /home/ec2-user/app.py &
  EOF
  )

  tags = {
    Name    = "${var.project_name}-app-ec2-az1"
    Tier    = "App"
    AZ      = "${var.aws_region}a"
    Project = var.project_name
  }
}

# --- App Tier EC2 (AZ-b) ---
resource "aws_instance" "app_az2" {
  ami                    = var.ami_id
  instance_type          = var.app_instance_type
  subnet_id              = aws_subnet.app_az2.id
  vpc_security_group_ids = [aws_security_group.app_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.app_profile.name

  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum update -y
    yum install -y python3
    nohup python3 -m http.server 8080 &
  EOF
  )

  tags = {
    Name    = "${var.project_name}-app-ec2-az2"
    Tier    = "App"
    AZ      = "${var.aws_region}b"
    Project = var.project_name
  }
}

# --- DB Tier EC2 (AZ-a) ---
resource "aws_instance" "db_az1" {
  ami                    = var.ami_id
  instance_type          = var.db_instance_type
  subnet_id              = aws_subnet.db_az1.id
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.db_profile.name

  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum update -y
    yum install -y mysql-server
    systemctl start mysqld
    systemctl enable mysqld
  EOF
  )

  tags = {
    Name    = "${var.project_name}-db-ec2-az1"
    Tier    = "DB"
    AZ      = "${var.aws_region}a"
    Project = var.project_name
  }
}

# --- DB Tier EC2 (AZ-b) ---
resource "aws_instance" "db_az2" {
  ami                    = var.ami_id
  instance_type          = var.db_instance_type
  subnet_id              = aws_subnet.db_az2.id
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.db_profile.name

  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum update -y
    yum install -y mysql-server
    systemctl start mysqld
    systemctl enable mysqld
  EOF
  )

  tags = {
    Name    = "${var.project_name}-db-ec2-az2"
    Tier    = "DB"
    AZ      = "${var.aws_region}b"
    Project = var.project_name
  }
}

##############################################################
# APPLICATION LOAD BALANCER
##############################################################
resource "aws_lb" "web_alb" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = [aws_subnet.web_az1.id, aws_subnet.web_az2.id]

  tags = {
    Name    = "${var.project_name}-alb"
    Project = var.project_name
  }
}

resource "aws_lb_target_group" "web_tg" {
  name     = "${var.project_name}-web-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    path                = "/"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name    = "${var.project_name}-web-tg"
    Project = var.project_name
  }
}

resource "aws_lb_target_group_attachment" "web_az1_attach" {
  target_group_arn = aws_lb_target_group.web_tg.arn
  target_id        = aws_instance.web_az1.id
  port             = 80
}

resource "aws_lb_target_group_attachment" "web_az2_attach" {
  target_group_arn = aws_lb_target_group.web_tg.arn
  target_id        = aws_instance.web_az2.id
  port             = 80
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.web_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web_tg.arn
  }
}
