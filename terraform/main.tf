  provider "aws" {
    region = "ap-northeast-2"
  }

  # Security Group for RDS
  resource "aws_security_group" "rds_sg" {
    name = "curizm-rds-security-group"

    ingress {
      from_port   = 5432
      to_port     = 5432
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"] # Open to all for testing. Restrict for production.
    }

    egress {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  # RDS Instance
  resource "aws_db_instance" "curizm_postgres" {
    allocated_storage      = 20
    storage_type           = "gp2"
    engine                 = "postgres"
    engine_version         = "16.1"
    instance_class         = "db.t3.micro"
    db_name                = "curizm"
    username               = "curizm_admin"
    password               = "curizm2025"
    publicly_accessible    = true # For public access during testing
    skip_final_snapshot    = true
    deletion_protection    = false
    backup_retention_period = 7

    vpc_security_group_ids = [aws_security_group.rds_sg.id]

    tags = {
      Name = "CurizmPostgresDatabase"
    }
  }

  # Output the RDS endpoint
  output "rds_endpoint" {
    value = aws_db_instance.curizm_postgres.endpoint
  }
