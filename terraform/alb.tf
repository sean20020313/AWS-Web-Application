
# 建立 Application Load Balancer
resource "aws_lb" "main" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"

  # 設定 ALB Security Group
  security_groups = [
    aws_security_group.alb.id
  ]

  # ALB 部署在兩個不同 AZ 的 Public Subnets
  subnets = [
    aws_subnet.public_a.id,
    aws_subnet.public_b.id
  ]

  # 關閉刪除保護，方便 Terraform destroy
  enable_deletion_protection = false

  tags = {
    Name        = "${var.project_name}-alb"
    Environment = var.environment
  }
}
