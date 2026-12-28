# Security policy

## Scope

`terraform-libraries` is a static template pack: Terraform modules, example roots, documentation and standard-library Node.js tooling. The maintainers never apply these templates, so no live infrastructure is operated in the name of this repository.

Issues that are in scope:

- A module or example that is **insecure by default** (public storage, open ingress, unencrypted volumes, over-broad IAM, hardcoded credentials).
- A real secret, account ID, domain or working credential accidentally committed to the repository.
- A vulnerability in the scripts under `tools/` (for example path traversal in the link checker or site builder).

## Reporting a vulnerability

Do not open a public issue for a suspected vulnerability or a leaked credential. Use GitHub's private vulnerability reporting:

1. Open the repository's **Security** tab.
2. Choose **Report a vulnerability** and describe the affected file, the impact and, if you can, a minimal reproduction.

If private reporting is unavailable to you, open an issue that describes only the class of problem (for example "possible credential pattern in a use case") without pasting the sensitive value.

## What to expect

- Acknowledgement within a few days.
- A fix or mitigation, plus a note in [CHANGELOG.md](CHANGELOG.md) when the issue affects a released version.
- Credit in the changelog unless you prefer to stay anonymous.

## Hardening notes for users

- The templates include placeholders such as `changeme` and `example.com`. Replace them only in your private copies; never commit real values back to a fork you plan to share.
- Run `node tools/validate.mjs --static-only` and a secret scanner (the CI workflow runs gitleaks) before pushing your own changes.
- `terraform.tfvars`, `*.tfstate`, `*.tfplan`, `.terraform/` and `.terraform.lock.hcl` are ignored in this pack; for production roots consider committing the lock file as described in the root README.
- Modules are pinned with `~>` constraints; review provider upgrade guides before widening them.
