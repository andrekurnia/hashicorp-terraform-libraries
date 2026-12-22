# docker/network - basic example

Creates bridge network `acme-demo-dev-app` with labels `project=demo`, `environment=dev` and `managed_by=terraform`.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
# set docker_host for your platform if needed (Windows: npipe:////./pipe/docker_engine)
terraform init
terraform plan
terraform apply
```

## Verify

```bash
docker network inspect "$(terraform output -raw network_name)" \
  --format '{{.Name}} driver={{.Driver}} internal={{.Internal}} labels={{.Labels}}'
docker network ls --filter name=acme-demo-dev-app
```

Expected outputs:

- `network_id` - 64-character network ID
- `network_name` - `acme-demo-dev-app`

The inspect line prints `acme-demo-dev-app driver=bridge internal=false` followed by the three standard labels.

## Destroy / cost

Networks are free. `terraform destroy` removes the network; Docker refuses while containers are still attached, so remove containers first.

Back to the module: [../../README.md](../../README.md)
