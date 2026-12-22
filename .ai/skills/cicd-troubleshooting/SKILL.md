---
name: cicd-troubleshooting
description: Diagnose and fix failing CI/CD pipelines (GitHub Actions, GitLab CI, Jenkins, CircleCI, and similar). Use when a build, test, or deploy job fails, hangs, or times out, or when the user shares a pipeline log or workflow file with an error.
---

# CI/CD Troubleshooting

## Procedure

1. Get the full log of the failing job and the pipeline config. On GitHub: `gh run view <run-id> --log-failed`.
2. Find the **first** error. Later errors are usually consequences of it.
3. Compare with the last passing run: commits, lockfile, runner image, action versions, secrets. If nothing in the repo changed, suspect a moved tag, a new runner image, or an expired credential.
4. Classify the failure: dependency, build, test, auth/permissions, timeout, infrastructure, or config.
5. Run the failing command locally when possible, then make the smallest fix.
6. Confirm with a new pipeline run. Without one, report the fix as unverified.

## Output format

````
## Failing step
<Job, step, and the first error line>

## Root cause
<Failure type, and one sentence on the cause>

## Fix
```diff
<Minimal change>
```

## Verification
<Link to the passing run, or "not yet run">

## Prevention
<One recommendation, if there is a useful one>
````

## Common pitfalls
- Do not hide a failure with `continue-on-error`, `|| true`, or a skipped test.
- Do not fix a flaky test with retries. Find the cause: timing, shared state, or a real race.
- Pin third-party actions to a full commit SHA. Tags can be moved.
- Secrets are not available to `pull_request` workflows from forks. Do not switch to `pull_request_target` with a checkout of the PR's code to get around it: that hands the secrets to untrusted code.
- If a log exposes a secret, rotate it. Deleting the log is not enough.

## Example

**Log**: `ExpiredTokenException: The security token included in the request is expired`

**Output**:
````
## Failing step
`deploy` job, `aws s3 sync`

## Root cause
Auth/permissions: temporary AWS credentials, including a session token, were saved as repository secrets and have expired.

## Fix
Use OIDC, so each run gets its own short-lived credentials:
```yaml
permissions:
  id-token: write   # required for OIDC
  contents: read
steps:
  - uses: aws-actions/configure-aws-credentials@<full-commit-sha>
    with:
      role-to-assume: arn:aws:iam::123456789012:role/github-deploy
      aws-region: us-east-1
```

## Verification
Not yet run. The IAM role needs a trust policy for this repository first.

## Prevention
Delete the stored AWS secrets once the OIDC deploy passes.
````
