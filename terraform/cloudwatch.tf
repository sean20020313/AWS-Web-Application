
resource "aws_cloudwatch_metric_alarm" "ec2_cpu" {
  alarm_name        = "${var.project_name}-ec2-high-cpu"
  alarm_description = "Alert when EC2 CPU utilization is too high"

  # 要監控哪個 AWS 服務
  namespace = "AWS/EC2"

  # 要監控哪個指標
  metric_name = "CPUUtilization"

  # 統計方式
  statistic = "Average"

  # 每 300 秒（5 分鐘）統計一次
  period = 300

  # 需要幾個統計區間符合條件
  evaluation_periods = 1

  # CPU 使用率達到或超過 80%
  threshold = 80

  comparison_operator = "GreaterThanOrEqualToThreshold"

  # 指定要監控哪一台 EC2
  dimensions = {
    InstanceId = aws_instance.web.id
  }

  # 不足資料時維持不足資料狀態
  treat_missing_data = "missing"

  tags = {
    Name        = "${var.project_name}-ec2-cpu-alarm"
    Environment = var.environment
  }
}



# 建立 RDS CPU 使用率的 CloudWatch 警報
resource "aws_cloudwatch_metric_alarm" "rds_cpu" {
  alarm_name        = "${var.project_name}-rds-high-cpu"
  alarm_description = "Alert when RDS CPU utilization is too high"

  # 指定要監控的 AWS 服務
  namespace = "AWS/RDS"

  # 指定要監控的指標：CPU 使用率
  metric_name = "CPUUtilization"

  # 使用平均值進行評估
  statistic = "Average"

  # 每 300 秒（5 分鐘）統計一次
  period = 300

  # 設定需要評估的統計區間數量
  evaluation_periods = 1

  # 當 CPU 使用率達到或超過 80% 時觸發警報
  threshold = 80

  # 設定比較條件：大於或等於門檻值
  comparison_operator = "GreaterThanOrEqualToThreshold"

  # 指定要監控的 RDS 資料庫
  dimensions = {
    DBInstanceIdentifier = aws_db_instance.main.id
  }

  # 當沒有監控資料時，將狀態視為資料不足
  treat_missing_data = "missing"

  tags = {
    Name        = "${var.project_name}-rds-cpu-alarm"
    Environment = var.environment
  }
}

# 建立 RDS 資料庫連線數的 CloudWatch 警報
resource "aws_cloudwatch_metric_alarm" "rds_connections" {
  alarm_name        = "${var.project_name}-rds-high-connections"
  alarm_description = "Alert when RDS database connections are too high"

  # 指定要監控的 AWS 服務
  namespace = "AWS/RDS"

  # 指定資料庫連線數指標
  metric_name = "DatabaseConnections"

  # 使用最大值，捕捉統計期間內的連線高峰
  statistic = "Maximum"

  # 每 300 秒（5 分鐘）統計一次
  period = 300

  # 評估一個統計區間
  evaluation_periods = 1

  # 範例門檻：連線數達到或超過 30 時觸發警報
  threshold = 30

  # 設定比較條件：大於或等於門檻值
  comparison_operator = "GreaterThanOrEqualToThreshold"

  # 指定要監控的 RDS 資料庫
  dimensions = {
    DBInstanceIdentifier = aws_db_instance.main.id
  }

  # 當沒有監控資料時，將狀態視為資料不足
  treat_missing_data = "missing"

  tags = {
    Name        = "${var.project_name}-rds-connections-alarm"
    Environment = var.environment
  }
}



