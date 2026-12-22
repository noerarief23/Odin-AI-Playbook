---
name: terraform-iac-review
description: Review Terraform or OpenTofu code and plans for security, unintended destroys, state safety, and version pinning. Use when reviewing .tf files or terraform plan output, before an apply, or when changing cloud infrastructure as code.
---

# Terraform IaC Review

Never run `apply`, `destroy`, `import`, or any `state` command that writes unless the user explicitly asks.

## Procedure

1. Run `terraform fmt -check` and `terraform validate`.
2. Read the plan before the code. Every `destroy` and `-/+` (replace) needs an explanation, above all on databases, disks, buckets, and DNS. Without a plan, say that the review is incomplete.
3. Check security:
   - Public access to storage, and `0.0.0.0/0` on SSH, RDP, or database ports.
   - `*` in IAM actions, resources, or trust policies.
   - Encryption at rest and in transit.
   - Secrets: values read through `data` sources or passed as variables are stored **in plain text in the state**, even when marked `sensitive`. Prefer provider-managed secrets such as `manage_master_user_password`, or ephemeral values and write-only arguments (Terraform 1.11+).
4. Check state: remote, encrypted, restricted access, and locked. For the S3 backend, use `use_lockfile = true` (Terraform 1.10+). DynamoDB locking is deprecated.
5. Check pinning: `required_version`, provider constraints, a committed `.terraform.lock.hcl`, and modules pinned to a version or commit SHA.
6. Check protection on stateful resources: `deletion_protection` on the resource itself **and** `prevent_destroy`.
7. Check tags and names against the project's convention.

## Output format

```
## Summary
<What this provisions or changes>

## Plan
<n> to add, <n> to change, <n> to destroy. <Explanation of each destroy or replace>

## Findings
### Critical / High / Medium / Low
- **[File:line]** <Issue>. **Fix**: <HCL change>.
```

## Common pitfalls
- Setting `count = 0` or `for_each = {}`, or deleting the block, **destroys** the resource. To stop managing it without destroying it, use a `removed` block with `lifecycle { destroy = false }` (Terraform 1.7+).
- Renaming a resource, or switching from `count` to `for_each`, destroys and recreates it unless you add a `moved` block.
- `prevent_destroy` stops protecting a resource once its block is deleted, and it does nothing against deletion from the console.

## Example

**Input**:
```hcl
resource "aws_db_instance" "main" {
  identifier          = "prod-db"
  skip_final_snapshot = true
}
```

**Output**:
````
### High
- **rds.tf:1** The production database can be deleted by one plan, with no final snapshot. **Fix**:
```hcl
  deletion_protection       = true
  skip_final_snapshot       = false
  final_snapshot_identifier = "prod-db-final"

  lifecycle {
    prevent_destroy = true
  }
```
````
