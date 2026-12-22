# gcp/service-account - basic example

Creates service account `acme-demo-dev-app` in your project with one project-level role, `roles/logging.logWriter`. No key is created.

## Run it

```bash
gcloud auth application-default login
cp terraform.tfvars.example terraform.tfvars
# set project to your own project ID
terraform init
terraform plan
terraform apply
```

## Verify

```bash
gcloud iam service-accounts describe "$(terraform output -raw service_account_email)" \
  --format='yaml(email,displayName,description)'
gcloud projects get-iam-policy "$(terraform output -raw service_account_email | cut -d@ -f2 | cut -d. -f1)" \
  --flatten='bindings[].members' \
  --filter="bindings.members:$(terraform output -raw service_account_email)" \
  --format='table(bindings.role)'
gcloud iam service-accounts keys list --iam-account "$(terraform output -raw service_account_email)"
```

Expected outputs:

- `service_account_id` - `acme-demo-dev-app`
- `service_account_email` - `acme-demo-dev-app@example-project.iam.gserviceaccount.com`
- `service_account_resource_name` - `projects/example-project/serviceAccounts/acme-demo-dev-app@example-project.iam.gserviceaccount.com`
- `iam_member` - `serviceAccount:acme-demo-dev-app@example-project.iam.gserviceaccount.com`

The role query lists only `roles/logging.logWriter`, and the keys list is empty.

## Destroy / cost

Service accounts and bindings are free. `terraform destroy` removes the account and its bindings. To test it without keys, impersonate it locally with `gcloud auth print-access-token --impersonate-service-account="$(terraform output -raw service_account_email)"` after granting yourself `roles/iam.serviceAccountTokenCreator`.
