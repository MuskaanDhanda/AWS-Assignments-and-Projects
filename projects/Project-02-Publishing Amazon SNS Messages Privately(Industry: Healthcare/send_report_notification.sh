cat << 'EOF' > send_report_notification.py
import boto3
import json

sns = boto3.client('sns', region_name='us-east-1')
topic_arn = '<YOUR_SNS_TOPIC_ARN>'

# Send a HIPAA-safe notification (no sensitive PHI in the push payload)
payload = {
    "default": "Your medical report #RPT-9042 is ready. Open the hospital mobile app to view it securely.",
    "GCM": json.dumps({
        "notification": {
            "title": "New Medical Report Available",
            "body": "Tap to log in and view your encrypted lab results."
        },
        "data": {
            "reportId": "RPT-9042",
            "action": "OPEN_SECURE_PORTAL"
        }
    })
}

response = sns.publish(
    TopicArn=topic_arn,
    Message=json.dumps(payload),
    MessageStructure='json',
    Subject='Hospital Report Ready'
)

print(f"Message published privately! MessageId: {response['MessageId']}")
EOF


