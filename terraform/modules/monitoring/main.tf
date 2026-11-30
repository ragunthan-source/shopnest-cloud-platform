# 1. SNS Topic for Operational Alerts
resource "aws_sns_topic" "alerts" {
  name = "shopnest-operational-alerts-${var.environment}"

  tags = {
    Name        = "shopnest-alerts-${var.environment}"
    Environment = var.environment
  }
}

# 2. CloudWatch Log Group for Application Pod Logs
resource "aws_cloudwatch_log_group" "application" {
  name              = "/shopnest/${var.environment}/application"
  retention_in_days = var.environment == "prod" ? 90 : 14

  tags = {
    Name        = "shopnest-app-logs-${var.environment}"
    Environment = var.environment
  }
}

# 3. RDS Alarms
resource "aws_cloudwatch_metric_alarm" "rds_high_cpu" {
  alarm_name          = "shopnest-rds-high-cpu-${var.environment}"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 3
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "Database CPU utilization exceeds 80% for 15 minutes"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  dimensions = {
    DBInstanceIdentifier = var.rds_instance_id
  }

  tags = {
    Environment = var.environment
  }
}

resource "aws_cloudwatch_metric_alarm" "rds_low_storage" {
  alarm_name          = "shopnest-rds-low-storage-${var.environment}"
  comparison_operator = "LessThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "FreeStorageSpace"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = 5000000000 # 5 GB in bytes
  alarm_description   = "RDS free storage is below 5 GB"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  dimensions = {
    DBInstanceIdentifier = var.rds_instance_id
  }

  tags = {
    Environment = var.environment
  }
}

resource "aws_cloudwatch_metric_alarm" "rds_high_connections" {
  alarm_name          = "shopnest-rds-high-connections-${var.environment}"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "DatabaseConnections"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "RDS active connections approaching pool limit"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  dimensions = {
    DBInstanceIdentifier = var.rds_instance_id
  }

  tags = {
    Environment = var.environment
  }
}
