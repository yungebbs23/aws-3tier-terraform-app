data "aws_caller_identity" "current" {}

locals {
    state_bucket_name = "${var.project_name}-state-${data.aws_caller_identity.current.account_id}"
}
resource "aws_s3_bucket" "tf_state"{
    bucket = local.state_bucket_name

    lifecycle {
        prevent_destroy = true
    }
}

resource "aws_s3_bucket_versioning" "tf_state" {
    bucket = aws_s3_bucket.tf_state.id
    versioning_configuration {
        status = "Enabled"
    }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "tf_state" {
    bucket = aws_s3_bucket.tf_state.id
    rule {
        apply_server_side_encryption_by_default {
            sse_algorithm = "AES256"
        }
    }
}

resource "aws_s3_bucket_public_access_block" "tf_state" {
    bucket = aws_s3_bucket.tf_state.id
    block_public_acls       = true
    block_public_policy     = true
    ignore_public_acls      = true
    restrict_public_buckets = true
}

resource "aws_budgets_budget" "monthly" {
    name              = "${var.project_name}-budget"
    budget_type       = "COST"
    limit_amount      = tostring(var.budget_limit_usd)
    limit_unit        = "USD"
    time_unit         = "MONTHLY"


    notification {
        comparison_operator = "GREATER_THAN"
        notification_type   = "ACTUAL"
        threshold           = 80
        threshold_type      = "PERCENTAGE"
       subscriber_email_addresses = [var.alert_email]
    }
}
