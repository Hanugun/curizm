terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.78"
    }
  }
}

provider "aws" {
  region = "ap-northeast-2"
}

variable "database_client_cidrs" {
  description = "IPv4 CIDR blocks for clients with private network access to PostgreSQL."
  type        = set(string)

  validation {
    condition = length(var.database_client_cidrs) > 0 && alltrue([
      for cidr in var.database_client_cidrs : can(cidrnetmask(cidr)) && try(tonumber(split("/", cidr)[1]) > 0, false)
    ])
    error_message = "Provide at least one IPv4 CIDR block, excluding /0 blocks."
  }
}

resource "aws_security_group" "rds_sg" {
  name = "curizm-rds-security-group"

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = var.database_client_cidrs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_instance" "curizm_postgres" {
  allocated_storage           = 20
  storage_type                = "gp2"
  engine                      = "postgres"
  engine_version              = "16.1"
  instance_class              = "db.t3.micro"
  db_name                     = "curizm"
  username                    = "curizm_admin"
  manage_master_user_password = true
  publicly_accessible         = false
  skip_final_snapshot         = true
  deletion_protection         = false
  backup_retention_period     = 7

  vpc_security_group_ids = [aws_security_group.rds_sg.id]

  tags = {
    Name = "CurizmPostgresDatabase"
  }
}

output "rds_endpoint" {
  value = aws_db_instance.curizm_postgres.endpoint
}
