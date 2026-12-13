
# 查詢最新的 Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  # 指定 AMI 名稱
  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  # 指定 CPU 架構
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  # 指定虛擬化類型
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# 建立 EC2 Web Server
resource "aws_instance" "web" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  # EC2 放置在 Private Subnet
  subnet_id = aws_subnet.private_a.id

  # 設定 EC2 Security Group
  vpc_security_group_ids = [
    aws_security_group.ec2.id
  ]

  # 掛載 IAM Instance Profile
  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name

  # 不配置 Public IP
  associate_public_ip_address = false

  # EC2 第一次啟動時執行 User Data
  user_data = <<-EOF
    #!/bin/bash
    set -e

    # 建立網站目錄
    mkdir -p /var/www/html

    # 建立網站首頁
    cat > /var/www/html/index.html <<'HTML'
    <html>
      <head>
        <title>My AWS Terraform Project</title>
      </head>
      <body>
        <h1>Hello from AWS EC2!</h1>
        <p>My first Terraform Web Application.</p>
      </body>
    </html>
    HTML

    # 確認 Python3 是否存在
    command -v python3

    # 建立 Systemd Web Server Service
    cat > /etc/systemd/system/web-server.service <<'SERVICE'
    [Unit]
    Description=Python Web Server
    After=network.target

    [Service]
    Type=simple
    WorkingDirectory=/var/www/html
    ExecStart=/usr/bin/python3 -m http.server 80 --bind 0.0.0.0
    Restart=always

    [Install]
    WantedBy=multi-user.target
    SERVICE

    # 重新載入 Systemd 並啟動服務
    systemctl daemon-reload
    systemctl enable web-server
    systemctl start web-server
  EOF

  tags = {
    Name        = "${var.project_name}-web-server"
    Environment = var.environment
  }
}
