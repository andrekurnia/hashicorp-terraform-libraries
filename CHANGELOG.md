# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `aws/modules/security-group` - security group with keyed ingress/egress rules, placeholder-free validation and an explicit egress policy.
- `aws/modules/alb` - internal-by-default application load balancer with target group, optional HTTPS listener and HTTP-to-HTTPS redirect.
- `kubernetes/modules/network-policy` - default-deny ingress, optional default-deny egress, DNS egress allowance and keyed ingress allow rules.
- `gcp/modules/firewall-rules` - map-driven `google_compute_firewall` rules plus an optional IAP-only SSH rule for an existing VPC.
- `azure/modules/log-analytics` - Log Analytics workspace with local authentication disabled and public ingestion/query off by default.
- Use cases `C1.19` to `C1.23` covering the five new modules; `aws/examples/web-app-stack` now includes a public ALB tier.
- Use cases `C1.24` to `C1.27`: private Cloud SQL on GCP with IAM auth, building and running a Docker image with Terraform, a hardened Kubernetes Deployment and Service, and Cloudflare custom WAF rules.
- Use cases `M1.17` to `M1.19`: an internet-facing AWS ALB behind Cloudflare with strict TLS and WAF, a Kubernetes ingress with cert-manager and default-deny NetworkPolicy, and a private GCP web tier with Cloud SQL on private IP.
- Use cases `H1.15` to `H1.17`: Azure management groups with policy assignments and provider aliases per subscription, GCP folders/projects with org policies, and GitHub Actions OIDC federation to AWS, GCP and Azure. The use-case index now holds 63 files (27 common, 19 mid, 17 heavy).
- `terraform test` suites (`tests/*.tftest.hcl`) using `mock_provider` for modules with real validation and naming logic.
- Community files: `CONTRIBUTING.md`, `SECURITY.md`, `CHANGELOG.md`, `CODEOWNERS`, issue and pull request templates, `.editorconfig` and Dependabot for GitHub Actions.
- `tools/lint-markdown.mjs` - stdlib-only Markdown hygiene checks.
- `tools/build-site.mjs` - static docs site generator plus GitHub Pages workflow (`.github/workflows/pages.yml`).
- `make markdown` and `make site` targets; `tools/apply-checks.sh` accepts `markdown` and `site`.
- CI: Markdown lint, gitleaks secret scan and module `terraform test` runs.
- Root README architecture diagram and "how the pieces fit" section.

## [1.0.0] - 2026-12-28

### Added

- `terraform-core` chapters on language fundamentals, state and backends, workspaces vs per-environment roots, module design, provider pinning, testing and CI patterns, plus the `standard-tags` module and five credential-free examples.
- Provider folders for `aws`, `azure`, `gcp`, `kubernetes`, `helm`, `docker`, `cloudflare`, `github` and `grafana`: 37 modules with `examples/basic`, top-level example roots and `backend.tf.example` templates.
- 48 use cases in `use-cases/` (18 common, 16 mid, 14 heavy) with a consistent nine-section format and a full index in `use-cases/README.md`.
- `tools/validate.mjs` (structure, naming, documentation coverage, secret patterns, `terraform fmt`/`validate`), `tools/check-links.mjs` and `tools/apply-checks.sh`.
- `Makefile`, `.tflint.hcl` and `.github/workflows/terraform.yml`.
- MIT `LICENSE` (Copyright (c) 2026 Andre Kurnia).

[Unreleased]: https://github.com/andrekurnia/hashicorp-terraform-libraries/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/andrekurnia/hashicorp-terraform-libraries/releases/tag/v1.0.0
