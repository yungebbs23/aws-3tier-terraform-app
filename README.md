# aws-3tier-terraform-app
AWS 3 tier web application Project 

I'm building a 3-tier web app on AWS (load balancer, app servers, database) using only Terraform. I started this after finishing the HashiCorp Terraform Associate course to practise on something closer to a real setup, after having built a web app through the console during my Cloud Computing Strategy and Governance certificate.

Still in progress. So far the network and security groups are done.

## What's built so far

- Bootstrap config that creates an S3 bucket for Terraform state and a budget alert
- Network module: VPC, 2 public and 2 private subnets across 2 AZs, internet gateway, NAT gateway, route tables
- Security module: separate security groups for the load balancer, app servers and database

## Layout

```
bootstrap/        S3 state bucket + budget alert (run once)
modules/network/  VPC, subnets, NAT, routing
modules/security/ security groups
envs/dev/         dev environment that uses the modules
```

## Some decisions I made

- State is stored remotely in S3 with locking turned on. I used the newer S3 lockfile option instead of a DynamoDB table.
- Nothing is hardcoded. Values come from tfvars files, and the backend config is passed in at init.
- Subnets use for_each keyed by AZ, so adding or removing one doesn't shift the others.
- There's a toggle for one NAT gateway (cheaper, for dev) or one per AZ (for prod). I can also turn NAT off completely when I don't need it.
- Security groups reference each other instead of IP ranges. The database only accepts traffic from the app security group, and the app only accepts traffic from the load balancer.
- No SSH. I'm planning to use SSM Session Manager to get onto instances.
- No long-lived access keys. I log in with `aws login`, which gives temporary credentials.

## Running it

You need Terraform 1.10+ and the AWS CLI.

```
cd bootstrap
cp terraform.tfvars.example terraform.tfvars   # add your values
terraform init
terraform apply

cd ../envs/dev
cp backend.hcl.example backend.hcl             # add the bucket name from bootstrap
cp terraform.tfvars.example terraform.tfvars
terraform init -backend-config=backend.hcl
terraform apply
```

I run `terraform destroy` at the end of each session to keep costs down.

- New `modules/compute`: IAM role and instance profile for SSM, launch template, ASG across 2 AZs
- Latest Amazon Linux 2023 AMI looked up from the public SSM parameter
- IMDSv2 required, encrypted gp3 root volume, no SSH or key pairs
- `common_tags` local shared between the provider and modules, since default_tags don't reach ASG instances

## Testing
- Connected through Session Manager; `curl localhost` returns the page
- Outbound HTTPS works through the NAT gateway; outbound HTTP (port 80) is blocked, as intended
- Destroyed after testing

## Problems I ran into

- My AWS account was set up with the new project-based sign-up, which has a policy blocking anything outside the project's region. I kept getting AccessDenied creating the S3 bucket until I figured out my AWS account defaulted into us-east-2 instead of us-east-1.
- Homebrew's terraform was stuck on 1.5.7, which doesn't support S3 state locking. I had to force update to terraforms latest version.
- Old access keys from my udemy practice course kept overriding my new login and caused "invalid token" errors. I deleted them as I've completed the course.
- I left a NAT gateway running overnight, noticed on terraform plan the next day. Reminder to double check console and ensure everything is properly destroyed. Hence why I added the toggle to turn it off.
- My first ASG failed with "Authentication Failure" because it tried to launch before the new IAM instance profile had propagated.


## Still to do
- [ ] Database: RDS with the password in Secrets Manager
- [ ] Prod environment
- [ ] GitHub Actions pipeline using OIDC
- [ ] Checkov / tflint

