# 🏥 Secure Healthcare Patient Report Notifications with AWS VPC & Amazon SNS




📋 Overview

Healthcare institutions must ensure that patient medical records and diagnostic notifications remain confidential and protected from public internet exposure.
This project implements a zero-public-internet notification architecture on AWS. A hospital report server hosted inside an isolated Amazon VPC publishes patient report alerts privately to Amazon SNS using AWS PrivateLink (VPC Interface Endpoints). Patients receive real-time push notifications on their mobile devices without sensitive healthcare traffic ever traversing the public internet.

🏗️ Architecture


<img width="332" height="397" alt="image" src="https://github.com/user-attachments/assets/f1603727-78fe-40b1-8b7a-fe9c7a1c5626" />


Key Components

• Amazon VPC & Private Subnet: Completely isolated network with no Internet Gateway or NAT Gateway.
• Amazon SNS Interface VPC Endpoint: Connects the VPC directly to Amazon SNS via private IP addresses using AWS PrivateLink.
• AWS SSM Interface Endpoints: Enables secure browser-based shell access to the private EC2 instance via AWS Systems Manager Session Manager without bastion hosts or SSH keys.
• Encrypted SNS Topic & Endpoint Policy: Encrypts messages at rest using AWS KMS and restricts publishing strictly to the authorized AWS Account.
• Least-Privilege IAM Instance Profile: Allows the EC2 server to publish only to the designated Patient-Report-Notifications topic.

📁 Repository Structure

<img width="445" height="98" alt="image" src="https://github.com/user-attachments/assets/fd7d19e7-bac9-4c0e-a73f-8a45a49a05fc" />


🚀 Deployment & Setup Guide


Prerequisites

• An active AWS Account with permissions to create CloudFormation stacks, VPCs, EC2 instances, IAM roles, and SNS topics.
• AWS CLI configured (optional, if deploying via terminal).

Step 1: Deploy Infrastructure with AWS CloudFormation

1. Navigate to the AWS CloudFormation console and click Create stack > With new resources.
2. Upload private-healthcare-sns.yaml and click Next.
3. Enter a stack name (e.g., Healthcare-Private-SNS) and click Next.
4. Acknowledge the IAM resource creation checkbox and click Submit.
5. Once the stack reaches CREATE_COMPLETE, open the Outputs tab and record:
	• SNSTopicArn
	• EC2InstanceId

Step 2: Subscribe a Patient Endpoint

1. Open the Amazon SNS console > Topics > select Patient-Report-Notifications.
2. Click Create subscription:
	• Mobile Push (Production): Choose Platform application endpoint (configured with FCM for Android or APNs for iOS).
	• Email/SMS (Testing): Choose Email, enter your email address, and confirm the subscription via the verification email.

Step 3: Connect Privately to the EC2 Server

1. Open the Amazon EC2 console > Instances > select Hospital-Report-Server.
2. Click Connect > select the Session Manager tab > click Connect.

Step 4: Verify Private DNS & Publish Report Notification

Inside the Session Manager terminal:

1. Confirm SNS resolves to a private VPC IP (10.0.1.x):
```

nslookup sns.<YOUR_REGION>.amazonaws.com

```

2. Publish a message privately via AWS CLI:
```
aws sns publish \
  --topic-arn "<YOUR_SNS_TOPIC_ARN>" \
  --message "Your lab report is ready. Please log in to the hospital mobile app to view it securely." \
  --region <YOUR_REGION>

```

3. Or publish structured mobile push payloads using Python (boto3):
```

python3 send_report_notification.py

```

🔒 Healthcare Security Best Practices

• Zero PHI in Push Payloads: Notification payloads contain only generic alerts (e.g., "New medical report available"). Patients authenticate inside the mobile application over TLS to view actual encrypted medical records.
• Network Isolation: Security groups strictly permit outbound/inbound HTTPS (TCP 443) traffic exclusively within the 10.0.1.0/24 subnet.
• VPC Endpoint Policy: Prevents compromised workloads from publishing data to external or unauthorized SNS topics.

🧹 Cleanup

To avoid ongoing hourly charges for VPC Interface Endpoints:
1. Open the AWS CloudFormation console.
2. Select Healthcare-Private-SNS and click Delete.
3. Confirm deletion to remove all provisioned resources.

