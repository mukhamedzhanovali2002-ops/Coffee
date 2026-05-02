## LAB-07 — Provisioners + Null Resource: file/remote-exec/local-exec

Мақсаты:
- EC2-ге файл көшіру (`provisioner "file"`)
- EC2 ішінде команда орындау (`remote-exec`)
- Локалда команда орындау (`null_resource` + `local-exec`)

### Пререквизит

- LAB-00 орындалған болуы керек.
- AWS-та `testkey` key-pair бар болсын.
- Сол key-pair-дің **private key** файлын осы папкаға салыңыз:
  - атауы: `testkey.pem`
  - құқықтары: `chmod 600 testkey.pem`

### Қадамдар

```bash
terraform init
terraform validate
terraform plan
terraform apply
```

Сосын SSH арқылы кіріп тексеру:

```bash
ssh -i testkey.pem ubuntu@<PUBLIC_IP>
ls -la
cat hello.txt
cat test-file.txt
cat server.txt
```

Тоқтату:

```bash
terraform destroy
```

### Дереккөз

- FastTerraform LAB-07: `https://github.com/omerbsezer/Fast-Terraform/blob/main/LAB07-Provisioners-Null-Resources.md`

