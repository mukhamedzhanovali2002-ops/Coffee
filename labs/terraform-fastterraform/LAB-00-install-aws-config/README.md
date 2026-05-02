## LAB-00 — Terraform install + AWS CLI configuration

Мақсаты: Terraform және AWS CLI орнатып, AWS credential-дерді дұрыс баптау.

### 1) Terraform орнату

Ресми нұсқаулық: `https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli`

Тексеру:

```bash
terraform -version
```

### 2) AWS CLI орнату

Ресми нұсқаулық: `https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html`

Тексеру:

```bash
aws --version
```

### 3) AWS credential конфигурациясы

AWS IAM қолданушыдан Access key жасаңыз да:

```bash
aws configure
```

Тексеру:

```bash
aws sts get-caller-identity
```

### Дереккөз

- FastTerraform LAB-00: `https://github.com/omerbsezer/Fast-Terraform/blob/main/LAB00-Terraform-Install-AWS-Configuration.md`

