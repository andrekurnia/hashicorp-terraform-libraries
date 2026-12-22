# 07 - CI patterns

The template pipeline is [.github/workflows/terraform.yml](../../.github/workflows/terraform.yml). It runs two jobs on every push and pull request.

## Job 1 - static checks (fast, no cloud)

```yaml
- run: node tools/validate.mjs --static-only
- run: node tools/check-links.mjs
```

The static validator checks structure, variable usage, output wiring, provider pins, secret-looking literals and placeholder markers. The link checker resolves every relative Markdown link. Neither needs a Terraform binary or credentials.

## Job 2 - Terraform checks

```yaml
- uses: hashicorp/setup-terraform@v3
  with:
    terraform_version: "1.17.3"
- run: terraform fmt -check -recursive -diff
- run: node tools/validate.mjs          # init -backend=false + validate per root
- run: (cd terraform-core/examples/testing && terraform test)
```

TFLint runs as an advisory step with `continue-on-error: true` until your team decides to make it blocking.

## Stages of a production pipeline

| Stage | Trigger | Command | Notes |
|---|---|---|---|
| Format | every PR | `terraform fmt -check -recursive` | Fail fast, no credentials. |
| Static checks | every PR | `node tools/validate.mjs --static-only` | Structure and secrets hygiene. |
| Validate | every PR | `terraform init -backend=false` + `validate` per root | No backend, no cloud. |
| Test | every PR | `terraform test` | Offline plan tests, `mock_provider` for apply tests. |
| Plan | PR to main | `terraform plan -lock=false -out=tfplan -detailed-exitcode` | Posts the plan to the PR; exit code 2 means drift/changes. |
| Apply | merge to main | `terraform apply tfplan` | Runs from the saved plan artifact, behind an environment approval. |

## Authentication: OIDC, no stored keys

Never store long-lived cloud keys in GitHub secrets. Use OpenID Connect federation:

- **AWS:** [aws/modules/github-oidc-role](../../aws/modules/github-oidc-role/README.md) creates the IAM OIDC provider and a role restricted to specific repositories, refs or environments.
- **GCP:** [gcp/modules/service-account](../../gcp/modules/service-account/README.md) supports Workload Identity Federation members (`roles/iam.workloadIdentityUser`).
- **Azure:** configure an app registration with federated credentials (or a user-assigned managed identity for self-hosted runners) and grant it the smallest role set it needs.

```yaml
permissions:
  id-token: write   # required for OIDC
  contents: read

jobs:
  plan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ secrets.AWS_ROLE_ARN }}
          aws-region: ${{ vars.AWS_REGION }}
      - uses: hashicorp/setup-terraform@v3
      - run: terraform init && terraform plan -out=tfplan
      - uses: actions/upload-artifact@v4
        with:
          name: tfplan
          path: tfplan
```

The full walkthrough is [M1.7 GitHub Actions OIDC keyless CI/CD](../../use-cases/mid/M1.7-github-actions-oidc-keyless-cicd.md).

## Plan artifacts and approvals

- Produce the plan once, upload it as an artifact, and apply exactly that artifact. Re-planning after approval lets new changes slip in.
- Use GitHub environments with required reviewers for production applies; scope OIDC trust policies to `repo:<owner>/<repo>:environment:prod` so only that job can assume the production role.
- Add a scheduled plan-only job with `-detailed-exitcode` to detect drift; see [H1.5 drift detection and plan-only pipelines](../../use-cases/heavy/H1.5-drift-detection-plan-only-pipelines.md).

## Performance and reliability

- Cache providers with `TF_PLUGIN_CACHE_DIR`. Terraform 1.6+ can reuse the lock file checksums across runs.
- Run roots in parallel by matrix (one matrix entry per root directory) instead of looping.
- Set `TF_IN_AUTOMATION=1`, `TF_INPUT=0` and `CHECKPOINT_DISABLE=1` so output is stable and nothing blocks on prompts.
- Keep state access read-only for plan jobs (`role` with read-only state bucket permissions) and write access only for apply jobs.

## Branch protection

Require the `static` and `terraform` jobs to pass before merging. Pair this with the branch protection rules created by the [github/modules/branch-protection](../../github/modules/branch-protection/README.md) module so the contract is enforceable in code.
