## LAB-05 — Dynamic Blocks: Security Group ingress rules

Мақсаты: Security Group-тың ingress ережелерін `dynamic` block арқылы қайталанбай жазу.

### Пререквизит

- LAB-00 орындалған болуы керек.
- AWS-та `testkey` key-pair бар болуы керек (EC2 → Key pairs).

### Қадамдар

```bash
terraform init
terraform validate
terraform plan
terraform apply
terraform destroy
```

### Нақтысы қайда

`locals.ingress_rules` ішінде порттар (22/80/443) анықталады, ал `dynamic "ingress"` сол тізіммен цикл жасайды.

### Дереккөз

- FastTerraform LAB-05: `https://github.com/omerbsezer/Fast-Terraform/blob/main/LAB05-Dynamic-Blocks-Security-Groups-EC2.md`

