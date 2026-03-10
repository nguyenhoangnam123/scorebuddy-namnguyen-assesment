## This repository is for Scorebuddy platform engineer assignment

## About assignment

```
You are asked to code a small AWS environment consisting of;
A VPC with at least one Private and one Public subnet
Two VMs, one in the Private subnet, one in the Public subnet
Restrict access to the VM in the Public subnet to a single IP address
Restrict access to the VM in the Private subnet to only from the VM in the Public subnet
Both VMs should be able to reach the internet (either directly or indirectly)
VMs can be Windows or Linux
The resources must be codified using either Terraform or OpenTofu
We must be able to use your code to provision and then deprovision the resources
You can put any necessary instructions into a README.md file All of the code, scripts, docs etc must be shared as a Git repository.
```

## Prerequisites to run infra

- AWS account with AdministratorAccess and aws cli is configured properly (for quick launch purpose)
- Terraform cli installed, version should be >= 1.11

## Bootstrap S3 bucket for state management

- At the first run, you need to create the S3 bucket to manage remote state later
- Steps to produce
1: Initial infrastructure

```
terraform init && terraform plan -out tfplan
```

2[Optional]: Migrate state in S3

- From `version.tf`. Open the comment for block backend "s3" {}
- Re-run terraform init for state migration. The bucket name is hardcoded as `scorebuddy-namnguyen-tf-state` and should be matched with bucket name in `main.tf`

```
terraform init -migrate-state -backend-config=remote_state.hcl
```


3: Teardown infrastructure
- Re-run terraform 
