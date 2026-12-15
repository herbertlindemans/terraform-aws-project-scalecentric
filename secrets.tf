resource "random_password" "db" {
  length           = 32
  special          = true
  override_special = "!#$%^&*()-_=+"
}

resource "aws_secretsmanager_secret" "db" {
  name                    = "${var.project_name}/database"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id = aws_secretsmanager_secret.db.id
  secret_string = jsonencode({
    username = var.db_username
    password = random_password.db.result
  })
}

resource "random_password" "basic_auth" {
  count            = var.basic_password == "" ? 1 : 0
  length           = 32
  special          = true
  override_special = "!#$%^&*()-_=+"
}

resource "random_password" "session" {
  length           = 64
  special          = true
  override_special = "!#$%^&*()-_=+"
}

resource "aws_secretsmanager_secret" "auth" {
  name                    = "${var.project_name}/auth"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "auth" {
  secret_id = aws_secretsmanager_secret.auth.id
  secret_string = jsonencode({
    session_secret        = random_password.session.result
    basic_username        = var.basic_username
    basic_password        = var.basic_password != "" ? var.basic_password : random_password.basic_auth[0].result
    google_allowed_emails = var.google_allowed_emails
  })
}

data "aws_secretsmanager_secret" "google_oauth" {
  name = var.google_oauth_secret_name
}
