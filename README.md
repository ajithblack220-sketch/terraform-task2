
# Terraform Task 2 - Multi-Region EC2 with Nginx

## Objective
Create two AWS EC2 instances in different regions
using Terraform and automatically install Nginx.

## AWS Regions
- Mumbai: ap-south-1
- Virginia: us-east-1

## Technologies
- AWS EC2
- Terraform
- AWS CLI
- Nginx

## Implementation
1. Configured AWS providers for two regions.
2. Created separate VPCs and subnets.
3. Configured Internet Gateways and route tables.
4. Configured security groups with HTTP port 80.
5. Created two EC2 instances using Amazon Linux 2023.
6. Installed Nginx automatically using Terraform user_data.
7. Enabled and started Nginx on both instances.

## Verification
Both Nginx servers returned HTTP 200 OK.

## Screenshots
See the screenshots folder for deployment and
Nginx verification evidence.

## Cleanup
After capturing all required evidence,
Terraform destroy will be used to remove
the created AWS infrastructure.
