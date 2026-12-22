# aws/rds-postgres

Private, encrypted PostgreSQL instance with an RDS-managed master password in Secrets Manager, automated backups and deletion protection.

## What it creates

| Resource | Purpose |
|---|---|
| `aws_db_subnet_group` | Places the instance in the given subnets (use private subnets). |
| `aws_db_instance` | PostgreSQL instance `<name_prefix>-<environment>-<db_suffix>`, never publicly accessible, storage encrypted, managed master password, final snapshot on destroy unless `skip_final_snapshot = true`. |

Minimum provider version: `hashicorp/aws ~> 6.0` (`manage_master_user_password` requires AWS provider 4.51+). The master password never appears in Terraform configuration or state; read it with `aws secretsmanager get-secret-value`.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every tag. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Prefix for the derived identifier. |
| `db_suffix` | `string` | `"app"` | Suffix distinguishing databases sharing one prefix. |
| `engine_version` | `string` | `"16"` | PostgreSQL version understood by RDS. |
| `instance_class` | `string` | `"db.t3.micro"` | RDS instance class. |
| `allocated_storage` | `number` | `20` | Initial storage in GiB. |
| `max_allocated_storage` | `number` | `100` | Storage autoscaling ceiling in GiB (`0` disables). |
| `storage_type` | `string` | `"gp3"` | EBS storage type. |
| `kms_key_arn` | `string` | `null` | Optional customer-managed KMS key. |
| `db_name` | `string` | `"app"` | Initial database name. |
| `master_username` | `string` | `"dbadmin"` | Master user name. |
| `port` | `number` | `5432` | Database port. |
| `multi_az` | `bool` | `false` | Multi-AZ standby. |
| `backup_retention_period` | `number` | `7` | Automated backup retention days (0-35). |
| `deletion_protection` | `bool` | `true` | Block accidental deletion. |
| `skip_final_snapshot` | `bool` | `false` | Skip the final snapshot on destroy. |
| `apply_immediately` | `bool` | `false` | Apply changes immediately. |
| `subnet_ids` | `list(string)` | n/a | Subnets for the DB subnet group. |
| `vpc_security_group_ids` | `list(string)` | n/a | Security groups allowing the database port. |
| `tags` | `map(string)` | `{}` | Extra tags; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `db_instance_id` | Identifier of the RDS instance. |
| `db_instance_arn` | ARN of the RDS instance. |
| `db_endpoint` | `host:port` connection endpoint. |
| `db_port` | Database port. |
| `master_user_secret_arn` | ARN of the Secrets Manager secret holding the master password. |

## Usage

```hcl
module "db" {
  source = "./modules/rds-postgres"

  project                = "payments"
  environment            = "prod"
  name_prefix            = "acme-payments"
  instance_class         = "db.r6g.large"
  multi_az               = true
  deletion_protection    = true
  subnet_ids             = module.vpc.private_subnet_ids
  vpc_security_group_ids = [aws_security_group.db.id]
}
```

Read the generated credentials:

```bash
aws secretsmanager get-secret-value --secret-id "$(terraform output -raw master_user_secret_arn)" --query SecretString --output text
```

## Cost and cleanup

Charged hourly for the instance class, plus gp3 storage, backups beyond the free tier tied to the instance, and Multi-AZ doubles the instance cost. Destroy requires `deletion_protection = false` first (apply that change, then run `terraform destroy`). With `skip_final_snapshot = false` a final snapshot is kept and billed until deleted.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
