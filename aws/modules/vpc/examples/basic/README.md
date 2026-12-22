# aws/vpc - basic example

Builds a two-AZ VPC with public and private `/24` subnets, one shared NAT gateway and flow logs.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

## Verify

```bash
aws ec2 describe-subnets --filters "Name=vpc-id,Values=$(terraform output -raw vpc_id)" \
  --query 'Subnets[].[CidrBlock,AvailabilityZone,MapPublicIpOnLaunch,Tags[?Key==`Name`].Value|[0]]' --output table
aws ec2 describe-route-tables --filters "Name=vpc-id,Values=$(terraform output -raw vpc_id)" \
  --query 'RouteTables[].[Tags[?Key==`Name`].Value|[0],Routes[].DestinationCidrBlock]' --output table
aws ec2 describe-flow-logs --filter "Name=resource-id,Values=$(terraform output -raw vpc_id)"
```

Expected outputs:

- `vpc_id` - ID of the new VPC
- `vpc_cidr_block` - `10.10.0.0/16`
- `public_subnet_ids` - two subnet IDs (`10.10.0.0/24`, `10.10.1.0/24`)
- `private_subnet_ids` - two subnet IDs (`10.10.10.0/24`, `10.10.11.0/24`)
- `availability_zones` - `["us-east-1a", "us-east-1b"]`

## Destroy / cost

```bash
terraform destroy
```

Costs while running: one NAT gateway (hourly + data processed), one Elastic IP (free while attached), flow log ingestion. Destroying removes the NAT gateway first, then the IGW and subnets.
