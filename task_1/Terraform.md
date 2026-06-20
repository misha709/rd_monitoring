# VM Provisioning with Terraform

Infrastructure code is located in [../shared/terraform](../shared/terraform).

## 1. Prepare tfvars

Create a local tfvars file from the template:

```bash
cd shared/terraform
cp terraform.tfvars.template terraform.tfvars
```

Edit terraform.tfvars and set:
- subscription_id
- allowed_ssh_ip (your current public IP in CIDR format, for example 1.2.3.4/32)
- optional overrides: location, vm_size, admin_username, project_name

## 2. Spin up VM

```bash
terraform init
terraform plan
terraform apply -auto-approve
```

## 3. Get connection details

```bash
terraform output public_ip
terraform output ssh_command
```

## 4. Destroy infrastructure

```bash
terraform destroy -auto-approve
```
