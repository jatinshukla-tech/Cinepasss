output "website_url" { value = "http://${aws_instance.web.public_ip}" }
output "ec2_instance_id" { value = aws_instance.web.id }
output "ec2_public_ip" { value = aws_instance.web.public_ip }
output "s3_bucket_names" { value = { for k, b in aws_s3_bucket.project : k => b.bucket } }
output "ssh_example" { value = "ssh -i /path/to/your-key.pem ec2-user@${aws_instance.web.public_ip}" }
