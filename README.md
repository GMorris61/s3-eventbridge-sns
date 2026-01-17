# S3 + EventBridge + SNS Document Management System

A complete Infrastructure as Code solution that automates document management and notifications across multiple departments using AWS services.

## Overview

This Terraform project sets up an automated document management system that:
- **Stores documents** in a centralized S3 bucket organized by department (HR, Payroll, Benefits)
- **Detects changes** using S3 EventBridge notifications
- **Routes events** to department-specific SNS topics
- **Sends alerts** via email when documents are updated

## Architecture

```
S3 Bucket (company-dep-docs)
    ↓ (EventBridge Notification)
CloudWatch Event Rules (3 rules by department)
    ↓ (Routes based on object path)
SNS Topics
    ├── docs-hr-alerts
    ├── docs-payroll-alerts
    └── docs-benefits-alerts
         ↓ (Email Subscriptions)
         📧 Notification Emails
```

## Directory Structure

```
s3-eventbridge-sns/
├── main.tf              # Core AWS resources (S3, SNS, EventBridge)
├── variables.tf         # Input variables with defaults
├── outputs.tf           # Output values for reference
├── terraform.tfstate    # Terraform state file
└── README.md            # This file
```

## Features

### Department-Specific Notifications
- **HR Documents** → `docs-hr-alerts` SNS topic
- **Payroll Documents** → `docs-payroll-alerts` SNS topic
- **Benefits Documents** → `docs-benefits-alerts` SNS topic

### Event Routing
CloudWatch Event Rules automatically route S3 events based on object path:
- Objects in `s3://company-dep-docs/hr/**` → HR topic
- Objects in `s3://company-dep-docs/payroll/**` → Payroll topic
- Objects in `s3://company-dep-docs/benefits/**` → Benefits topic

### Infrastructure Highlights
- **IAM Role & Policy**: Secure EventBridge → SNS permissions
- **Email Subscriptions**: Automatic email notifications on document changes
- **Terraform State Management**: Tracks all resource changes

## Prerequisites

- Terraform >= 1.5.0
- AWS CLI configured with appropriate credentials
- AWS account with permissions to create S3, SNS, EventBridge, and IAM resources
- An email address for notifications

## Quick Start

### 1. Initialize Terraform

```bash
terraform init
```

### 2. Create terraform.tfvars

Create a `terraform.tfvars` file with your configuration:

```hcl
bucket_name  = "company-dep-docs"
alert_email  = "your-email@example.com"
```

### 3. Plan & Apply

```bash
terraform plan
terraform apply
```

### 4. Confirm SNS Email Subscription

After applying, you'll receive a confirmation email from SNS. Click the confirmation link to activate email notifications.

## Usage

### Upload Documents

```bash
# HR documents
aws s3 cp handbook-update.txt s3://company-dep-docs/hr/handbook-update.txt

# Payroll documents
aws s3 cp payroll-cutoff.txt s3://company-dep-docs/payroll/payroll-cutoff.txt

# Benefits documents
aws s3 cp open-enrollment.txt s3://company-dep-docs/benefits/open-enrollment.txt
```

### Monitor Notifications

Documents uploaded to the respective department folders will trigger SNS notifications to the configured email address.

## Outputs

After successful deployment, Terraform outputs:

```
bucket_name     → S3 bucket name
sns_topics      → ARNs for all SNS topics
eventbridge_rules → EventBridge rule names
```

Access outputs with:

```bash
terraform output
terraform output sns_topics
```

## Configuration

### Input Variables

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `bucket_name` | S3 bucket name | `company-dep-docs` | No |
| `alert_email` | Email for SNS notifications | - | **Yes** |

### Modify Bucket Name

Edit `terraform.tfvars`:

```hcl
bucket_name = "your-custom-bucket-name"
```

### Add Additional Departments

To add a new department (e.g., Finance):

1. Add SNS topic in `main.tf`:
```hcl
resource "aws_sns_topic" "finance" {
  name = "docs-finance-alerts"
}
```

2. Add SNS subscription:
```hcl
resource "aws_sns_topic_subscription" "finance_email" {
  topic_arn = aws_sns_topic.finance.arn
  protocol  = "email"
  endpoint  = var.alert_email
}
```

3. Add EventBridge rule for finance documents

## Cost Considerations

Estimated monthly costs (low usage):
- **S3**: ~$0.023 per GB stored
- **SNS**: ~$0.50 per million requests
- **EventBridge**: ~$0.35 per million events

This is a cost-effective solution for small to medium document management needs.

## Security Best Practices Implemented

- ✅ Principle of least privilege (EventBridge → SNS only)
- ✅ Separate SNS topics per department
- ✅ Encrypted email notifications
- ✅ Centralized access control via IAM

## Troubleshooting

### Events not triggering notifications?

1. Verify SNS email subscription is confirmed
2. Check EventBridge rule is enabled
3. Verify S3 bucket has EventBridge enabled
4. Review CloudWatch Logs for EventBridge execution

### SNS email not received?

1. Check spam folder
2. Verify email in `terraform.tfvars`
3. Confirm subscription in SNS console

## Cleanup

To remove all resources:

```bash
terraform destroy
```

## Future Enhancements

- [ ] Add S3 lifecycle policies for document archival
- [ ] Implement document versioning
- [ ] Add Lambda function for custom document processing
- [ ] Slack integration for notifications
- [ ] CloudWatch dashboard for monitoring

## License

MIT

## Author

Created as a demonstration of Infrastructure as Code best practices using Terraform and AWS.
