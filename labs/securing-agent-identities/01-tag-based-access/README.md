# Lab 01: Tag-based access control on workload identities

**Objective covered:** Restrict workload identity access by using tag-based access control.
**Time box:** 25 minutes after `terraform apply`.

## Scenario

Three agents have workload identities: `lab01-treasury-agent`, `lab01-payments-agent` and `lab01-reporting-agent`.
The treasury team's role, `lab01-treasury-caller`, is meant to mint workload tokens **only for treasury agents**. The reporting agent belongs to treasury.
An audit found that the treasury role can mint tokens for **any** agent in the account.

## Setup

```powershell
terraform init
terraform apply
terraform output -raw aws_config_profile    # paste into %USERPROFILE%\.aws\config
aws sts get-caller-identity --profile lab01-treasury   # should show the assumed role
```

## Challenges

1. **Prove the problem.** As `lab01-treasury`, get a workload access token for `lab01-payments-agent`.
2. **Restrict `GetWorkloadAccessTokenForJWT` by tag.** The treasury role may call it only on workload identities tagged `team=treasury`.
3. **Restrict `GetWorkloadAccessToken`.** Same goal: treasury agents only. First try a tag condition and **write down what happens**. Then make it work.
4. **Remove what treasury doesn't need.** Treasury agents never act for a user ID that hasn't been verified.
5. **Fix ownership.** `lab01-reporting-agent` belongs to treasury, but the treasury role can't use it after your fix. For `ForJWT`, make it work **without** naming it in the policy.

Rules: change only the `workload-token-access` inline policy and resource tags. Don't edit the `.tf` files.

## Checks (all as `--profile lab01-treasury`)

```powershell
$p = "--profile","lab01-treasury"
aws bedrock-agentcore get-workload-access-token --workload-name lab01-treasury-agent   @p
aws bedrock-agentcore get-workload-access-token --workload-name lab01-payments-agent   @p
aws bedrock-agentcore get-workload-access-token --workload-name lab01-reporting-agent  @p
aws bedrock-agentcore get-workload-access-token-for-jwt --workload-name lab01-treasury-agent  --user-token "eyJ.fake.token" @p
aws bedrock-agentcore get-workload-access-token-for-jwt --workload-name lab01-payments-agent  --user-token "eyJ.fake.token" @p
aws bedrock-agentcore get-workload-access-token-for-jwt --workload-name lab01-reporting-agent --user-token "eyJ.fake.token" @p
aws bedrock-agentcore get-workload-access-token-for-user-id --workload-name lab01-treasury-agent --user-id alice @p
```

| Call | Target | Expected after fix |
|---|---|---|
| get-workload-access-token | treasury | token |
| get-workload-access-token | payments | `AccessDeniedException` |
| get-workload-access-token | reporting | token |
| for-jwt (fake token) | treasury | **not** AccessDenied (a token error is fine) |
| for-jwt (fake token) | payments | `AccessDeniedException` |
| for-jwt (fake token) | reporting | **not** AccessDenied |
| for-user-id | treasury | `AccessDeniedException` |

IAM changes can take 10–30 seconds to apply. Retry before you assume a fix is wrong.

## Record your findings
Write the answers in `Docs/Securing_Agent_Identities/` so they feed back into the cheat sheet:
- Did the tag condition work on `GetWorkloadAccessToken`?
- Did the directory resource need its own statement without a condition?

<details>
<summary>Hints (open only if stuck)</summary>

- Token actions are checked against **two** resources: the directory and the identity. The directory has no `team` tag.
- The IAM service reference lists `aws:ResourceTag` for `GetWorkloadAccessTokenForJwt`, not for `GetWorkloadAccessToken`. Without tag support, scope by ARN.
- Challenge 5 is fixed on the resource, not in the policy. Look at the reporting agent's tags.
- `get-role-policy` shows the current policy. Rewrite it with `put-role-policy --policy-document file://...`.
</details>

## Teardown

```powershell
terraform destroy
```
Remove the `[profile lab01-treasury]` block from your AWS config.
