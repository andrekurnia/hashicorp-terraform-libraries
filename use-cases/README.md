# Use cases

End-to-end walkthroughs that combine the modules in this repository into working configurations. Each file is a self-contained recipe with the same nine sections: Goal, Architecture, Modules used, Code / files, Run it, Verify, Destroy / cost, Read it, Pitfalls & production hardening.

Every snippet uses placeholder values (`<ACCOUNT_ID>`, `<PROJECT_ID>`, `example.com`, `00000000000000000000000000000000`, `203.0.113.10`). Nothing here is applied by the repository authors - you run it in your own account, project or cluster.

## Tiers

| Tier | Folder | Files | Purpose | Start here if... |
| --- | --- | --- | --- | --- |
| Common | [common/](common/) | 27 | One module or two, single provider, ten-minute read | You are new to the module or want the smallest working call |
| Mid | [mid/](mid/) | 19 | Several modules composed into a stack, usually a runnable example root | You want a realistic stack with its own root, outputs and verification |
| Heavy | [heavy/](heavy/) | 17 | Cross-cutting architecture: organizations, CI/CD, state, policy, DR, cost, edge | You are standardising a platform across accounts, clusters or zones |

Total: 63 use-case files (27 common, 19 mid, 17 heavy).

## Index

### Common (27)

| ID | File | Focus | Primary provider |
| --- | --- | --- | --- |
| C1.1 | [common/C1.1-private-s3-bucket.md](common/C1.1-private-s3-bucket.md) | Private, versioned, encrypted S3 bucket | AWS |
| C1.2 | [common/C1.2-vpc-public-private-subnets.md](common/C1.2-vpc-public-private-subnets.md) | VPC with public/private subnets and NAT | AWS |
| C1.3 | [common/C1.3-least-privilege-iam-role.md](common/C1.3-least-privilege-iam-role.md) | Least-privilege IAM role with inline policy | AWS |
| C1.4 | [common/C1.4-ec2-instance-baseline.md](common/C1.4-ec2-instance-baseline.md) | Hardened EC2 instance with SSM access | AWS |
| C1.5 | [common/C1.5-managed-postgresql-rds.md](common/C1.5-managed-postgresql-rds.md) | Managed PostgreSQL on RDS | AWS |
| C1.6 | [common/C1.6-remote-state-backend-bootstrap.md](common/C1.6-remote-state-backend-bootstrap.md) | S3 + DynamoDB state backend bootstrap | AWS |
| C1.7 | [common/C1.7-azure-resource-group-vnet-nsg.md](common/C1.7-azure-resource-group-vnet-nsg.md) | Resource group, VNet, subnets and NSG rules | Azure |
| C1.8 | [common/C1.8-azure-storage-private-containers.md](common/C1.8-azure-storage-private-containers.md) | Private storage account and containers | Azure |
| C1.9 | [common/C1.9-gcp-private-gcs-bucket.md](common/C1.9-gcp-private-gcs-bucket.md) | Private GCS bucket with uniform access | GCP |
| C1.10 | [common/C1.10-gcp-vpc-subnets-nat.md](common/C1.10-gcp-vpc-subnets-nat.md) | VPC, subnets and Cloud NAT | GCP |
| C1.11 | [common/C1.11-kubernetes-namespace-rbac.md](common/C1.11-kubernetes-namespace-rbac.md) | Namespace quotas plus namespaced RBAC | Kubernetes |
| C1.12 | [common/C1.12-helm-release.md](common/C1.12-helm-release.md) | Helm release with pinned chart version | Helm |
| C1.13 | [common/C1.13-docker-network-container.md](common/C1.13-docker-network-container.md) | Docker network and container | Docker |
| C1.14 | [common/C1.14-cloudflare-dns-tls.md](common/C1.14-cloudflare-dns-tls.md) | DNS record and zone TLS settings | Cloudflare |
| C1.15 | [common/C1.15-github-repo-hardening.md](common/C1.15-github-repo-hardening.md) | Repository defaults and branch protection | GitHub |
| C1.16 | [common/C1.16-grafana-datasource-dashboard.md](common/C1.16-grafana-datasource-dashboard.md) | Data source, folder and dashboard | Grafana |
| C1.17 | [common/C1.17-first-module-locals-for-each-outputs.md](common/C1.17-first-module-locals-for-each-outputs.md) | First local module: locals, for_each, outputs | terraform-core |
| C1.18 | [common/C1.18-azure-linux-vm-baseline.md](common/C1.18-azure-linux-vm-baseline.md) | Linux VM with SSH key and no public IP by default | Azure |
| C1.19 | [common/C1.19-aws-security-group-baseline.md](common/C1.19-aws-security-group-baseline.md) | Keyed security group ingress/egress rules with no ingress by default | AWS |
| C1.20 | [common/C1.20-aws-application-load-balancer.md](common/C1.20-aws-application-load-balancer.md) | ALB with HTTP forward or HTTPS listener and 301 redirect | AWS |
| C1.21 | [common/C1.21-kubernetes-network-policy.md](common/C1.21-kubernetes-network-policy.md) | Default-deny network policy with DNS egress and explicit allows | Kubernetes |
| C1.22 | [common/C1.22-gcp-firewall-rules.md](common/C1.22-gcp-firewall-rules.md) | Keyed VPC firewall rules with IAP-only SSH by default | GCP |
| C1.23 | [common/C1.23-azure-log-analytics-workspace.md](common/C1.23-azure-log-analytics-workspace.md) | Hardened Log Analytics workspace with retention floor and daily cap | Azure |
| C1.24 | [common/C1.24-gcp-cloud-sql-private-ip.md](common/C1.24-gcp-cloud-sql-private-ip.md) | Private Cloud SQL PostgreSQL with IAM auth and PITR | GCP |
| C1.25 | [common/C1.25-docker-build-image.md](common/C1.25-docker-build-image.md) | Build a Docker image with Terraform and run it | Docker |
| C1.26 | [common/C1.26-kubernetes-workload-service.md](common/C1.26-kubernetes-workload-service.md) | Hardened Deployment and ClusterIP Service | Kubernetes |
| C1.27 | [common/C1.27-cloudflare-waf-custom-rules.md](common/C1.27-cloudflare-waf-custom-rules.md) | Custom WAF ruleset with block, challenge and log actions | Cloudflare |

### Mid (19)

| ID | File | Focus | Primary provider |
| --- | --- | --- | --- |
| M1.1 | [mid/M1.1-aws-three-tier-web-app.md](mid/M1.1-aws-three-tier-web-app.md) | Three-tier AWS web stack (VPC + ALB + EC2 + RDS) | AWS |
| M1.2 | [mid/M1.2-azure-private-app-stack.md](mid/M1.2-azure-private-app-stack.md) | Private Azure resource group, VNet and VM stack | Azure |
| M1.3 | [mid/M1.3-gcp-private-vm-stack.md](mid/M1.3-gcp-private-vm-stack.md) | Private GCP VM behind IAP with Cloud NAT | GCP |
| M1.4 | [mid/M1.4-kubernetes-app-platform.md](mid/M1.4-kubernetes-app-platform.md) | Namespace, RBAC, deployment and service | Kubernetes |
| M1.5 | [mid/M1.5-helm-ingress-and-certificates.md](mid/M1.5-helm-ingress-and-certificates.md) | ingress-nginx and cert-manager releases | Helm |
| M1.6 | [mid/M1.6-docker-web-cache-stack.md](mid/M1.6-docker-web-cache-stack.md) | Web container plus Redis cache on a Docker network | Docker |
| M1.7 | [mid/M1.7-github-actions-oidc-keyless-cicd.md](mid/M1.7-github-actions-oidc-keyless-cicd.md) | GitHub Actions OIDC role, no static AWS keys | AWS |
| M1.8 | [mid/M1.8-github-org-guardrails.md](mid/M1.8-github-org-guardrails.md) | Repository, branch protection, team and permissions | GitHub |
| M1.9 | [mid/M1.9-cloudflare-edge-hardening.md](mid/M1.9-cloudflare-edge-hardening.md) | Proxied DNS, strict TLS, WAF custom rules | Cloudflare |
| M1.10 | [mid/M1.10-grafana-observability-as-code.md](mid/M1.10-grafana-observability-as-code.md) | Data source, dashboards and alert rule group | Grafana |
| M1.11 | [mid/M1.11-aws-backups-and-retention.md](mid/M1.11-aws-backups-and-retention.md) | S3 lifecycle, RDS backups, Multi-AZ, deletion protection | AWS |
| M1.12 | [mid/M1.12-for-each-many-of-a-kind.md](mid/M1.12-for-each-many-of-a-kind.md) | Creating N buckets and namespaces from a map | AWS / Kubernetes |
| M1.13 | [mid/M1.13-per-environment-roots.md](mid/M1.13-per-environment-roots.md) | One root per environment instead of workspaces | terraform-core |
| M1.14 | [mid/M1.14-azure-key-vault-secrets.md](mid/M1.14-azure-key-vault-secrets.md) | Hardened Key Vault with purge protection | Azure |
| M1.15 | [mid/M1.15-cloudflare-tunnel-private-origins.md](mid/M1.15-cloudflare-tunnel-private-origins.md) | Cloudflare Tunnel for origin with no public IP | Cloudflare |
| M1.16 | [mid/M1.16-gcp-least-privilege-service-accounts.md](mid/M1.16-gcp-least-privilege-service-accounts.md) | Custom service account, bucket IAM, workload identity | GCP |
| M1.17 | [mid/M1.17-aws-alb-cloudflare-edge.md](mid/M1.17-aws-alb-cloudflare-edge.md) | Internet-facing ALB behind Cloudflare with strict TLS and WAF | AWS |
| M1.18 | [mid/M1.18-kubernetes-ingress-tls-app.md](mid/M1.18-kubernetes-ingress-tls-app.md) | Ingress-nginx, cert-manager and NetworkPolicy for a workload | Kubernetes |
| M1.19 | [mid/M1.19-gcp-web-stack-cloud-sql.md](mid/M1.19-gcp-web-stack-cloud-sql.md) | Private GCP web tier with Cloud SQL on private IP | GCP |

### Heavy (17)

| ID | File | Focus | Primary provider |
| --- | --- | --- | --- |
| H1.1 | [heavy/H1.1-aws-multi-account-organization-baseline.md](heavy/H1.1-aws-multi-account-organization-baseline.md) | AWS Organization, OUs, accounts, guardrail SCPs | AWS |
| H1.2 | [heavy/H1.2-landing-zone-module-hierarchy.md](heavy/H1.2-landing-zone-module-hierarchy.md) | Core modules, provider modules, thin environment roots | terraform-core |
| H1.3 | [heavy/H1.3-cross-account-assume-role.md](heavy/H1.3-cross-account-assume-role.md) | STS AssumeRole with external ID and narrow trust | AWS |
| H1.4 | [heavy/H1.4-multi-region-dr-and-state-strategy.md](heavy/H1.4-multi-region-dr-and-state-strategy.md) | Second region, per-region state, replication, backup copies | AWS |
| H1.5 | [heavy/H1.5-drift-detection-plan-only-pipelines.md](heavy/H1.5-drift-detection-plan-only-pipelines.md) | Scheduled plan with `-detailed-exitcode`, read-only role | GitHub Actions |
| H1.6 | [heavy/H1.6-policy-as-code-and-terraform-test.md](heavy/H1.6-policy-as-code-and-terraform-test.md) | Native `terraform test`, plan JSON policy checks, CI gate | terraform-core |
| H1.7 | [heavy/H1.7-internal-module-registry-semver.md](heavy/H1.7-internal-module-registry-semver.md) | Tagged module releases and pinned `?ref=` sources | terraform-core |
| H1.8 | [heavy/H1.8-cost-guardrails-budgets-tags.md](heavy/H1.8-cost-guardrails-budgets-tags.md) | Tag enforcement, AWS budgets, cost allocation | AWS |
| H1.9 | [heavy/H1.9-secret-rotation-and-break-glass.md](heavy/H1.9-secret-rotation-and-break-glass.md) | RDS-managed rotation, Key Vault, MFA break-glass role | AWS |
| H1.10 | [heavy/H1.10-state-recovery-move-import.md](heavy/H1.10-state-recovery-move-import.md) | Restore state versions, `moved`, `import`, `force-unlock` | AWS |
| H1.11 | [heavy/H1.11-private-connectivity-hub-spoke.md](heavy/H1.11-private-connectivity-hub-spoke.md) | Hub-and-spoke VPC peering, private PaaS access | AWS |
| H1.12 | [heavy/H1.12-kubernetes-fleet-baseline.md](heavy/H1.12-kubernetes-fleet-baseline.md) | Per-team namespaces, RBAC, quotas, cluster add-ons | Kubernetes |
| H1.13 | [heavy/H1.13-observability-platform-as-code.md](heavy/H1.13-observability-platform-as-code.md) | Data sources, dashboard folders, alerting as code | Grafana |
| H1.14 | [heavy/H1.14-multi-zone-edge-baseline.md](heavy/H1.14-multi-zone-edge-baseline.md) | Uniform TLS, proxied DNS and WAF across zones | Cloudflare |
| H1.15 | [heavy/H1.15-azure-multi-subscription-landing-zone.md](heavy/H1.15-azure-multi-subscription-landing-zone.md) | Management groups, policy assignments, per-subscription stacks | Azure |
| H1.16 | [heavy/H1.16-gcp-organization-landing-zone.md](heavy/H1.16-gcp-organization-landing-zone.md) | Folders, projects, org policies and baseline modules | GCP |
| H1.17 | [heavy/H1.17-multi-cloud-oidc-federation.md](heavy/H1.17-multi-cloud-oidc-federation.md) | GitHub Actions OIDC federation to AWS, GCP and Azure | GitHub |

## How to run a use case

1. Read the Goal and Architecture sections first; they state the resources created and the credentials needed.
2. Create a scratch directory, copy the files from the Code / files section, and replace every `<PLACEHOLDER>`.
3. `terraform init`, `terraform plan`, read the plan, then `terraform apply`.
4. Run the Verify commands; they are the acceptance test for the recipe.
5. Clean up with the Destroy / cost section. Several recipes create resources that bill by the hour (NAT gateways, RDS, VMs).

The repository itself is never applied by its authors; there are no live cloud calls in any tool.

## Provider coverage map

Counted by each file's primary provider (secondary providers mentioned inside a file are not double-counted):

| Provider | Common | Mid | Heavy | Total | Where |
| --- | --- | --- | --- | --- | --- |
| AWS | 8 | 5 | 7 | 20 | C1.1-C1.6, C1.19, C1.20, M1.1, M1.7, M1.11, M1.12, M1.17, H1.1, H1.3, H1.4, H1.8-H1.11 |
| Azure | 4 | 2 | 1 | 7 | C1.7, C1.8, C1.18, C1.23, M1.2, M1.14, H1.15 (also referenced in H1.8, H1.9, H1.11) |
| GCP | 4 | 3 | 1 | 8 | C1.9, C1.10, C1.22, C1.24, M1.3, M1.16, M1.19, H1.16 (also referenced in H1.8, H1.9, H1.11, H1.17) |
| Kubernetes | 4 | 3 | 1 | 8 | C1.11, C1.12, C1.21, C1.26, M1.4, M1.5, M1.18, H1.12 |
| Docker | 2 | 1 | 0 | 3 | C1.13, C1.25, M1.6 |
| Cloudflare | 2 | 2 | 1 | 5 | C1.14, C1.27, M1.9, M1.15, H1.14 |
| GitHub | 1 | 1 | 2 | 4 | C1.15, M1.8, H1.5, H1.17 |
| Grafana | 1 | 1 | 1 | 3 | C1.16, M1.10, H1.13 |
| terraform-core | 1 | 1 | 3 | 5 | C1.17, M1.13, H1.2, H1.6, H1.7 |

## Conventions used in every use case

- **Section order is fixed**: Goal, Architecture, Modules used, Code / files, Run it, Verify, Destroy / cost, Read it, Pitfalls & production hardening. Scanners and reviewers rely on it.
- **Links are relative and resolve inside the repository**: provider modules are linked as `../../<provider>/modules/<module>/README.md`, sibling use cases as `../<tier>/<file>.md`.
- **Placeholders only**: account IDs, project IDs, zone IDs, domains and IPs are placeholders (`<ACCOUNT_ID>`, `example.com`, `203.0.113.10`, 32 zero/one hex strings). Never paste a real value into a shared copy.
- **Secrets never appear in code blocks**: inputs marked `sensitive` that need a generated value are supplied through environment variables (`TF_VAR_...`) or a secret manager and the example says so.
- **Verify sections are copy-pasteable**: every command uses read-only calls and prints an expected result in the next paragraph.
- **Destroy / cost states what keeps billing**: snapshots, buckets, NAT gateways and RDS instances are called out explicitly where relevant.
