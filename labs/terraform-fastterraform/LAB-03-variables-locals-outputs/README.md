## LAB-03 — Variables, Locals, Outputs: VPC + Subnet + IGW + RouteTable + EC2

Мақсаты: Terraform-да `variables.tf`, `locals`, `output` арқылы инфраны параметрлеу.

### Пререквизит

- LAB-00 орындалған болуы керек (`aws configure`).

### Қадамдар (DEV)

```bash
terraform init
terraform validate
terraform plan --var-file="terraform-dev.tfvars"
terraform apply --var-file="terraform-dev.tfvars"
terraform destroy --var-file="terraform-dev.tfvars"
```

### Қадамдар (PROD)

```bash
terraform plan --var-file="terraform-prod.tfvars"
terraform apply --var-file="terraform-prod.tfvars"
terraform destroy --var-file="terraform-prod.tfvars"
```

### Файлдар

- `main.tf` — VPC + subnet + routing + EC2
- `variables.tf` — input variables
- `terraform-dev.tfvars`, `terraform-prod.tfvars` — env параметрлері

### Дереккөз

- FastTerraform LAB-03: `https://github.com/omerbsezer/Fast-Terraform/blob/main/LAB03-Variables-Locals-Output-EC2.md`

