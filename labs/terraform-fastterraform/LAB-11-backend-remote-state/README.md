## LAB-11 — Backend: Remote State (S3)

Мақсаты: `terraform.tfstate` файлын локалда емес, S3 bucket ішінде сақтау.

### Пререквизит

- LAB-00 орындалған болуы керек.
- AWS-та S3 bucket жасаңыз:
  - мысалы: `terraform-state` (әлемде unique болуы керек)
  - region: `eu-central-1`

### 1) Bucket атауын орнату

`main.tf` ішіндегі:

- `backend "s3" { bucket = "terraform-state" ... }`

Соны өз bucket атыңызға ауыстырыңыз.

### 2) Іске қосу

```bash
terraform init
terraform validate
terraform plan
terraform apply
```

State файлын S3 ішінен көресіз: `coffeehouse/terraform.tfstate`.

### 3) State-ті локалға шығару (оқу үшін)

```bash
terraform state pull > terraform.tfstate
```

### 4) Тазалау

```bash
terraform destroy
```

### Дереккөз

- FastTerraform LAB-11: `https://github.com/omerbsezer/Fast-Terraform/blob/main/LAB11-Backend-Remote-State.md`

