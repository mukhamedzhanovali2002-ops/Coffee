## Terraform LABs (FastTerraform) — 6 выбранных лабораторных

Бұл папка `omerbsezer/Fast-Terraform` материалдары бойынша **6 LAB**-ты осы жобаға “copy & run” форматта енгізеді.

Таңдалған LAB-тар:
- **LAB-00**: Terraform install + AWS CLI config
- **LAB-02**: Resources — Basic EC2
- **LAB-03**: Variables/Locals/Outputs — EC2 + VPC
- **LAB-05**: Dynamic Blocks — Security Group ingress rules
- **LAB-07**: Provisioners + Null Resource — file/remote-exec/local-exec
- **LAB-11**: Backend (Remote State) — S3 state

### Маңызды ескертулер

- Бұл LAB-тар **AWS** қажет етеді (IAM access key, region, AMI, key-pair).
- Қауіпсіздік үшін `0.0.0.0/0` және ашық SSH/HTTP порттары LAB мақсатында ғана.
- Қызметтер ақылы болуы мүмкін, міндетті түрде соңында `terraform destroy` жасаңыз.

### Қалай іске қосылады (барлығына ортақ)

Әр LAB бөлек папкада. Кіру:

```bash
cd labs/terraform-fastterraform/LAB-XX-....
terraform init
terraform validate
terraform plan
terraform apply
terraform destroy
```

### Дереккөз

Нұсқаулықтар осы репоға негізделген: `https://github.com/omerbsezer/Fast-Terraform`

