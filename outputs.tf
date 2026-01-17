output "bucket_name" {
  description = "The S3 bucket name"
  value       = aws_s3_bucket.docs.bucket
}

output "sns_topics" {
  description = "SNS topic ARNs"
  value = {
    hr       = aws_sns_topic.hr.arn
    payroll  = aws_sns_topic.payroll.arn
    benefits = aws_sns_topic.benefits.arn
  }
}

output "eventbridge_rules" {
  description = "EventBridge rule names"
  value = {
    hr       = aws_cloudwatch_event_rule.hr_docs.name
    payroll  = aws_cloudwatch_event_rule.payroll_docs.name
    benefits = aws_cloudwatch_event_rule.benefits_docs.name
  }
}
