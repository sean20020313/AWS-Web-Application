resource "aws_db_subnet_group" "main" {
  name = "${var.project_name}-ab-subnet-group"

  subnet_ids = [
    aws_subnet.private_a.id,
    aws_subnet.private_b.id
  ]

  tags = {
    Name        = "${var.project_name}-db-subnet-group"
    Environment = var.environment
  }
}


# Create RDS MySQL Database Instance
resource "aws_db_instance" "main" {
  identifier = "${var.project_name}-mysql"

  engine         = "mysql"
  instance_class = "db.t3.micro"

  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = "appdb"
  username = var.db_username
  password = var.db_password
  port     = 3306

  # Use the private DB subnet group
  db_subnet_group_name = aws_db_subnet_group.main.name

  # Attach the RDS security group
  vpc_security_group_ids = [
    aws_security_group.rds.id
  ]

  # Keep the database private
  publicly_accessible = false

  # Use Single-AZ deployment to reduce costs
  multi_az = false

  # Disable automated backups
  backup_retention_period = 0

  # Database deletion settings
  skip_final_snapshot = true
  deletion_protection = false
  apply_immediately   = true

  tags = {
    Name        = "${var.project_name}-mysql"
    Environment = var.environment
  }
}
