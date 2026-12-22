# gcp/cloud-sql - basic example

Creates a VPC with a `data` subnet plus a private PostgreSQL 16 Cloud SQL instance `acme-demo-dev-pg`. The instance has no public IP, reserves an internal `/16` range peered to the VPC, keeps daily backups with point-in-time recovery and enables IAM database authentication.

## Before you apply

Enable the required APIs once per project:

```bash
gcloud services enable servicenetworking.googleapis.com sqladmin.googleapis.com
```

## Run it

```bash
gcloud auth application-default login
cp terraform.tfvars.example terraform.tfvars
# set project to your own project ID
terraform init
terraform plan
terraform apply
```

Creation takes several minutes. Only one private service connection may exist per VPC; do not run this example twice against the same VPC.

## Verify

```bash
gcloud sql instances describe "$(terraform output -raw instance_name)" \
  --format='yaml(name,region,databaseVersion,settings.tier,settings.ipConfiguration.ipv4Enabled,settings.ipConfiguration.privateNetwork,settings.backupConfiguration.enabled,settings.backupConfiguration.pointInTimeRecoveryEnabled,settings.databaseFlags)'
gcloud sql databases list --instance "$(terraform output -raw instance_name)"
terraform output private_ip_address
```

Expected outputs:

- `network_name` - `acme-demo-dev-vpc`
- `instance_name` - `acme-demo-dev-pg`
- `connection_name` - `<project>:us-central1:acme-demo-dev-pg`
- `private_ip_address` - an address in the reserved range (not in `10.10.2.0/24`)
- `database_name` - `app`
- `instance_self_link` - self link of the instance

`ipv4Enabled` is `false`, the database flag `cloudsql.iam_authentication` is `on`, and the database list contains `app` next to the system databases (`postgres`).

## Destroy / cost

The db-f1-micro tier bills hourly plus SSD storage and backup storage beyond the free allowance. Deletion protection blocks `terraform destroy`; disable it first:

```bash
terraform apply -var="deletion_protection=false"
terraform destroy
```

The reserved internal range and the service networking connection are destroyed with the root, in the right order.
