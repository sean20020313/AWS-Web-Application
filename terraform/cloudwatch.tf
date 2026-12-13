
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
