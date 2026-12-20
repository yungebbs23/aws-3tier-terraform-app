# AWS 3-Tier Web App with Terraform

I built a 3-tier web app on AWS (load balancer, app servers, MySQL database) using only Terraform, deployed through a GitHub Actions pipeline. I started this after finishing the HashiCorp Terraform Associate course to practise on something closer to a real setup, after having built a web app through the console during my Cloud Computing Strategy and Governance certificate.

## Architecture

```mermaid
flowchart TB
    User([Users]) --> ALB
    subgraph VPC["VPC (us-east-2)"]
        subgraph Public["Public subnets (2 AZs)"]
            ALB[Application Load Balancer]
            NAT[NAT gateway]
        end
        subgraph Private["Private subnets (2 AZs)"]
            ASG[EC2 Auto Scaling Group<br/>nginx]
            RDS[(RDS MySQL)]
        end
    end
    ALB --> ASG
    ASG --> RDS
    ASG -. updates, SSM .-> NAT
    SM[Secrets Manager] -. DB credentials .-> ASG
```

## What's in it

- **Bootstrap:** S3 bucket for Terraform state, a budget alert, and the GitHub OIDC roles for CI
- **Network:** VPC across 2 AZs, public and private subnets, internet gateway, NAT gateway (one shared in dev, one per AZ in prod), route tables
- **Security:** separate security groups for the load balancer, app servers and database, chained so each tier only accepts traffic from the one in front of it
- **Load balancer:** application load balancer in the public subnets with health checks
- **Compute:** auto scaling group of EC2 instances (nginx on Amazon Linux 2023) in the private subnets
- **Database:** RDS MySQL in the private subnets. RDS creates the password and keeps it in Secrets Manager, so it's never in my code or Terraform state
- **Environments:** dev and prod use exactly the same code. Only the tfvars and backend files differ
- **CI/CD:** GitHub Actions with OIDC, so no AWS keys are stored in GitHub

## Pipeline

- Every pull request runs TFLint, a Checkov security scan, and a Terraform plan for both dev and prod
- Merging to main applies dev, but only after I approve it
- A manual workflow destroys dev when I'm done
- Pull requests get a read-only AWS role. Only the approved dev environment can use the role that makes changes
- Branch protection on main requires every check to pass before a merge

## Layout

```
bootstrap/          S3 state bucket, budget alert, GitHub OIDC roles (run once)
modules/network/    VPC, subnets, NAT, routing
modules/security/   security groups
modules/alb/        load balancer, target group, listener
modules/compute/    launch template, auto scaling group, IAM
modules/database/   RDS MySQL
envs/dev/           dev environment
envs/prod/          prod environment (same code, different values)
.github/workflows/  CI/CD pipeline
```

## Some decisions I made

- State is stored remotely in S3 with locking turned on, one state file per environment. I used the newer S3 lockfile option instead of a DynamoDB table.
- Nothing is hardcoded. Values come from tfvars files, and the backend config is passed in at init.
- Subnets use for_each keyed by AZ, so adding or removing one doesn't shift the others.
- There's a toggle for one NAT gateway (cheaper, for dev) or one per AZ (for prod). I can also turn NAT off completely when I don't need it.
- Security groups reference each other instead of IP ranges. The database only accepts traffic from the app security group, and the app only accepts traffic from the load balancer. The database has no outbound rules at all.
- No SSH or key pairs. I connect to instances with SSM Session Manager.
- IMDSv2 is required and root volumes are encrypted gp3.
- The latest Amazon Linux 2023 AMI is looked up from the public SSM parameter instead of hardcoding an ID.
- `common_tags` is shared between the provider and the modules, because default_tags don't reach instances launched by an auto scaling group.
- The auto scaling group uses the load balancer's health checks, so an instance whose web server is broken gets replaced, not just one that's stopped.
- The app's IAM role can read only the one database secret.
- The database module defaults to deletion protection on. Dev turns it off for quick teardown, prod keeps it, with Multi-AZ and 7 days of backups.
- No long-lived access keys. I log in with `aws login`, which gives temporary credentials, and the pipeline uses OIDC.
- Checkov findings are either fixed or skipped with a written reason next to the code.

## Running it

You need Terraform 1.10+ and the AWS CLI.

```
cd bootstrap
cp terraform.tfvars.example terraform.tfvars   # add your values
terraform init
terraform apply

cd ../envs/dev
cp backend.hcl.example backend.hcl             # add the bucket name from bootstrap
terraform init -backend-config=backend.hcl
terraform apply
```

I run `terraform destroy` at the end of each session to keep costs down.

## Testing

- Opened the app through the load balancer and refreshed it, watching it switch between instances in both AZs
- Stopped nginx on one instance. The load balancer marked it unhealthy and the auto scaling group replaced it
- Terminated an instance and watched the auto scaling group launch a replacement
- Connected through Session Manager; `curl localhost` returns the page
- Outbound HTTPS works through the NAT gateway; outbound HTTP (port 80) is blocked, as intended
- Connected to MySQL from an app server using the secret from Secrets Manager, and confirmed the database times out from outside the VPC
- Destroyed after testing

## Problems I ran into

- My AWS account was set up with the new project-based sign-up, which has a policy blocking anything outside the project's region. I kept getting AccessDenied creating the S3 bucket until I figured out my AWS account defaulted into us-east-2 instead of us-east-1.
- Homebrew's terraform was stuck on 1.5.7, which doesn't support S3 state locking. I had to install the latest version from HashiCorp's own Homebrew tap.
- Old access keys from my Udemy practice course kept overriding my new login and caused "invalid token" errors. I deleted them as I've completed the course.
- I left a NAT gateway running overnight, noticed on terraform plan the next day. Reminder to double check the console and ensure everything is properly destroyed. Hence why I added the toggle to turn it off.
- My first ASG failed with "Authentication Failure" because it tried to launch before the new IAM instance profile had propagated. I added a short wait between the IAM resources and the ASG.
- A `count` based on the database secret ARN failed at plan time, because the ARN doesn't exist until apply. I switched to a true/false variable.
- Copying my dev files into prod almost gave prod an unprotected database. Terraform's undeclared-variable warnings caught it.
- The pipeline's OIDC login kept failing with AccessDenied. CloudTrail showed GitHub was sending a subject with my owner and repo ID numbers in it, so I updated the role trust to match. That's also more secure, since a recreated repo with the same name can't use the role.
- My first role ARN secrets had quote marks copied in from the Terraform output, which broke the AWS login step in the pipeline.
- I merged a pull request while its security scan was still failing, so I added branch protection that requires every check to pass before merging.

## What I'd add for real production

- HTTPS on the load balancer with an ACM certificate and a domain in Route 53
- VPC flow logs, load balancer access logs and WAF
- RDS enhanced monitoring and Performance Insights
- A scoped-down apply role instead of AdministratorAccess
- Larger instance sizes for prod
