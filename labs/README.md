# Sandbox Labs

Each lab builds a **broken** environment with Terraform. You fix it with the console or CLI (like the exam), check it, then destroy it and move on.

## One-time setup

1. **Use a personal AWS account**, not a work one. Turn on MFA for root and don't use root day to day.
2. **Admin access for the CLI.** Use IAM Identity Center with a user that has `AdministratorAccess`, then:
   ```powershell
   aws configure sso --profile simulearn
   aws sso login --profile simulearn
   aws sts get-caller-identity --profile simulearn
   ```
3. **Budget alarm.** Billing → Budgets → Create budget → monthly cost budget of **$10**, alert to your email at 80%.
4. **Tools:**
   ```powershell
   winget install Amazon.AWSCLI
   winget install Hashicorp.Terraform
   winget install Amazon.SessionManagerPlugin   # needed from lab 02
   aws --version; terraform -version
   aws bedrock-agentcore-control help           # must work; if not, update the AWS CLI
   ```
5. **Region:** us-east-1 for everything.
6. **Bedrock model access** (from lab 03): Bedrock console → Model access → check that Amazon Nova Lite is available.

## Lab loop

```powershell
cd labs\securing-agent-identities\01-tag-based-access
terraform init
terraform apply          # builds the broken environment
# ... read the lab README, fix things with console/CLI, run the checks ...
terraform apply          # optional: resets everything to broken, to practise again
terraform destroy        # always, when done
aws resourcegroupstaggingapi get-resources --tag-filters Key=Project,Values=awsSimuLearn --profile simulearn
# the last command should return an empty list
```

Fix in the **console/CLI**, not in the `.tf` files. The exam gives you a console, not Terraform.

## Labs: Securing Agent Identities

| # | Lab | Concept | Cost |
|---|---|---|---|
| 01 | [tag-based-access](securing-agent-identities/01-tag-based-access/) | ABAC on workload identities | ~$0 |
| 02 | self-hosted-identity | Workload identity for an agent on EC2 via SSM | cents/hour (t3.micro) |
| 03 | scoped-jwt-inbound | Cognito M2M + runtime JWT authorizer with scopes | cents |
| 04 | sigv4-path | IAM/SigV4 caller for a service | cents |
| 05 | migrate-to-jwt | ForUserId → ForJWT, deny the unverified path | cents |
| 06 | detect-identity-events | CloudTrail data events → CloudWatch metric filter → alarm | cents |
| 07 | timed-mock | All of the above broken at once, 135 minutes | ~$1 |

Labs 02–07 are built one at a time, after the previous one is done.
