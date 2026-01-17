terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# -----------------------
# S3 bucket + EventBridge
# -----------------------

resource "aws_s3_bucket" "docs" {
  bucket = var.bucket_name
}

resource "aws_s3_bucket_notification" "docs_eventbridge" {
  bucket = aws_s3_bucket.docs.id
  eventbridge = true
}

# -----------------------
# SNS Topics
# -----------------------

resource "aws_sns_topic" "hr" {
  name = "docs-hr-alerts"
}

resource "aws_sns_topic" "payroll" {
  name = "docs-payroll-alerts"
}

resource "aws_sns_topic" "benefits" {
  name = "docs-benefits-alerts"
}

# -----------------------
# SNS Email Subscriptions
# -----------------------

resource "aws_sns_topic_subscription" "hr_email" {
  topic_arn = aws_sns_topic.hr.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

resource "aws_sns_topic_subscription" "payroll_email" {
  topic_arn = aws_sns_topic.payroll.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

resource "aws_sns_topic_subscription" "benefits_email" {
  topic_arn = aws_sns_topic.benefits.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# -----------------------
# IAM Role for EventBridge → SNS
# -----------------------

data "aws_iam_policy_document" "eventbridge_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "eventbridge_to_sns" {
  name               = "eventbridge-to-sns-role"
  assume_role_policy = data.aws_iam_policy_document.eventbridge_assume_role.json
}

data "aws_iam_policy_document" "eventbridge_to_sns_policy" {
  statement {
    actions = ["sns:Publish"]
    resources = [
      aws_sns_topic.hr.arn,
      aws_sns_topic.payroll.arn,
      aws_sns_topic.benefits.arn
    ]
  }
}

resource "aws_iam_role_policy" "eventbridge_to_sns" {
  name   = "eventbridge-to-sns-policy"
  role   = aws_iam_role.eventbridge_to_sns.id
  policy = data.aws_iam_policy_document.eventbridge_to_sns_policy.json
}

# -----------------------
# EventBridge Rules + Targets
# -----------------------

resource "aws_cloudwatch_event_rule" "hr_docs" {
  name        = "hr-docs-upload-rule"
  description = "Route hr/ uploads to docs-hr-alerts"

  event_pattern = jsonencode({
    "source" : ["aws.s3"],
    "detail-type" : ["Object Created"],
    "detail" : {
      "bucket" : { "name" : [aws_s3_bucket.docs.bucket] },
      "object" : { "key" : [{ "prefix" : "hr/" }] }
    }
  })
}

resource "aws_cloudwatch_event_target" "hr_docs_target" {
  rule      = aws_cloudwatch_event_rule.hr_docs.name
  target_id = "hr-sns-target"
  arn       = aws_sns_topic.hr.arn
  role_arn  = aws_iam_role.eventbridge_to_sns.arn
}

# Repeat for payroll and benefits (same pattern)
resource "aws_cloudwatch_event_rule" "payroll_docs" {
  name        = "payroll-docs-upload-rule"
  description = "Route payroll/ uploads to docs-payroll-alerts"

  event_pattern = jsonencode({
    "source" : ["aws.s3"],
    "detail-type" : ["Object Created"],
    "detail" : {
      "bucket" : { "name" : [aws_s3_bucket.docs.bucket] },
      "object" : { "key" : [{ "prefix" : "payroll/" }] }
    }
  })
}

resource "aws_cloudwatch_event_target" "payroll_docs_target" {
  rule      = aws_cloudwatch_event_rule.payroll_docs.name
  target_id = "payroll-sns-target"
  arn       = aws_sns_topic.payroll.arn
  role_arn  = aws_iam_role.eventbridge_to_sns.arn
}

resource "aws_cloudwatch_event_rule" "benefits_docs" {
  name        = "benefits-docs-upload-rule"
  description = "Route benefits/ uploads to docs-benefits-alerts"

  event_pattern = jsonencode({
    "source" : ["aws.s3"],
    "detail-type" : ["Object Created"],
    "detail" : {
      "bucket" : { "name" : [aws_s3_bucket.docs.bucket] },
      "object" : { "key" : [{ "prefix" : "benefits/" }] }
    }
  })
}

resource "aws_cloudwatch_event_target" "benefits_docs_target" {
  rule      = aws_cloudwatch_event_rule.benefits_docs.name
  target_id = "benefits-sns-target"
  arn       = aws_sns_topic.benefits.arn
  role_arn  = aws_iam_role.eventbridge_to_sns.arn
}
