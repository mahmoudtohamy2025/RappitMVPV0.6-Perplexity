# Database Subnet Group
resource "aws_db_subnet_group" "default" {
  name       = "${var.environment}-db-subnet-group"
  subnet_ids = aws_subnet.private[*].id

  tags = {
    Name = "${var.environment}-db-subnet-group"
  }
}

# Generate random password for DB
resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# Store password in Secrets Manager
resource "aws_secretsmanager_secret" "db_credentials" {
  name = "${var.environment}/rappit/database-url"
}

resource "aws_secretsmanager_secret_version" "db_credentials" {
  secret_id     = aws_secretsmanager_secret.db_credentials.id
  secret_string = jsonencode({
    username = "rappit_admin"
    password = random_password.db_password.result
    host     = aws_db_instance.default.address
    port     = 5432
    dbname   = "rappit"
    engine   = "postgres"
    # Connection string format for Prisma
    url      = "postgresql://rappit_admin:${random_password.db_password.result}@${aws_db_instance.default.address}:5432/rappit"
  })
}

# RDS Instance
resource "aws_db_instance" "default" {
  identifier        = "${var.environment}-rappit-db"
  allocated_storage = 20
  storage_type      = "gp3"
  engine            = "postgres"
  engine_version    = "15.4"
  instance_class    = var.db_instance_class # db.t4g.large
  db_name           = "rappit"
  username          = "rappit_admin"
  password          = random_password.db_password.result

  multi_az               = true # Requirement: High Availability
  db_subnet_group_name   = aws_db_subnet_group.default.name
  vpc_security_group_ids = [aws_security_group.database.id]

  skip_final_snapshot = true # For staging only
  publicly_accessible = false

  backup_retention_period = 7
  backup_window           = "03:00-04:00"

  tags = {
    Name = "${var.environment}-rappit-db"
  }
}
