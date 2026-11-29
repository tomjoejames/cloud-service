import boto3

ses = boto3.client("ses", region_name="eu-north-1")

SENDER = "yourverifiedemail@gmail.com"

RECIPIENTS = [
    "recipient1@gmail.com",
    "recipient2@gmail.com",
    "recipient3@gmail.com"
]

def lambda_handler(event, context):
    subject = "AWS Lambda Mass Email"
    body = "Hello! This is a sample email sent using AWS Lambda and Amazon SES."

    results = []

    for recipient in RECIPIENTS:
        response = ses.send_email(
            Source=SENDER,
            Destination={
                "ToAddresses": [recipient]
            },
            Message={
                "Subject": {"Data": subject},
                "Body": {
                    "Text": {"Data": body}
                }
            }
        )

        results.append({
            "recipient": recipient,
            "message_id": response["MessageId"]
        })

    return {
        "statusCode": 200,
        "body": results
    }
