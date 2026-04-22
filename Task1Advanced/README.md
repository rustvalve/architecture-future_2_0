# Task1Advanced — переиспользуемый Terraform-модуль VM

Переиспользуемый модуль Terraform для создания виртуальной машины
в Yandex Cloud с подключаемым диском и сетевым интерфейсом.
Модуль параметризован и используется одновременно для трёх окружений:
`dev`, `stage`, `prod` — каждое со своим `.tfvars`-файлом.

## Структура

```
Task1Advanced/
├── modules/
│   └── vm/
│       ├── main.tf          # ресурсы: ВМ, подключаемый диск, сеть
│       ├── variables.tf     # входные параметры модуля
│       └── outputs.tf       # выходные значения
└── envs/
    ├── dev/
    │   ├── providers.tf
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── outputs.tf
    │   └── dev.tfvars
    ├── stage/
    │   ├── providers.tf
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── outputs.tf
    │   └── stage.tfvars
    └── prod/
        ├── providers.tf
        ├── main.tf
        ├── variables.tf
        ├── outputs.tf
        └── prod.tfvars
```

## Что делает модуль `modules/vm`

Создаёт в Yandex Cloud:
1. `yandex_compute_disk` — дополнительный подключаемый диск.
2. `yandex_compute_instance` — виртуальную машину с:
   - заданным количеством vCPU и RAM,
   - загрузочным диском из указанного образа,
   - подключённым вторичным диском,
   - сетевым интерфейсом в указанной подсети,
   - SSH-ключом, проброшенным через `metadata` и `cloud-init`.

Внутри модуля нет захардкоженных значений, специфичных для окружений —
всё передаётся через переменные.

## Параметры модуля (`modules/vm/variables.tf`)

| Имя | Тип | Обязательный | По умолчанию | Описание |
|---|---|---|---|---|
| `name` | string | да | — | Имя ВМ |
| `zone` | string | да | — | Зона доступности |
| `cores` | number | да | — | Количество vCPU |
| `memory` | number | да | — | RAM в ГБ |
| `core_fraction` | number | нет | `100` | Базовая производительность vCPU (%) |
| `platform_id` | string | нет | `standard-v3` | Платформа ВМ |
| `boot_disk_image_id` | string | да | — | ID образа загрузочного диска |
| `boot_disk_size` | number | нет | `20` | Размер загрузочного диска, ГБ |
| `boot_disk_type` | string | нет | `network-hdd` | Тип загрузочного диска |
| `secondary_disk_size` | number | да | — | Размер подключаемого диска, ГБ |
| `secondary_disk_type` | string | нет | `network-hdd` | Тип подключаемого диска |
| `subnet_id` | string | да | — | ID подсети |
| `nat` | bool | нет | `false` | Публичный IPv4 |
| `ssh_user` | string | нет | `ubuntu` | Имя пользователя для SSH |
| `ssh_public_key` | string | да | — | Публичный SSH-ключ |
| `labels` | map(string) | нет | `{}` | Метки ресурсов |
| `preemptible` | bool | нет | `false` | Прерываемая ВМ |

## Выходы модуля (`modules/vm/outputs.tf`)

| Имя | Описание |
|---|---|
| `vm_id` | ID созданной ВМ |
| `vm_name` | Имя ВМ |
| `vm_fqdn` | FQDN ВМ |
| `internal_ip` | Внутренний IP |
| `external_ip` | Внешний IP (если `nat = true`) |
| `secondary_disk_id` | ID подключаемого диска |
| `secondary_disk_name` | Имя подключаемого диска |
| `subnet_id` | ID подсети, к которой подключена ВМ |

## Предварительные требования

- Terraform `>= 1.3.0`.
- Provider `yandex-cloud/yandex >= 0.100.0`.
- Аутентификация в Yandex Cloud (переменные окружения
  `YC_TOKEN` / `YC_SERVICE_ACCOUNT_KEY_FILE`, либо `yc` CLI).
- Перед первым запуском подставьте реальные значения
  `cloud_id`, `folder_id`, `subnet_id`, `boot_disk_image_id`,
  `ssh_public_key` в соответствующий `*.tfvars`.

## Как запустить каждое окружение

Все команды выполняются из директории конкретного окружения.

### Dev

```bash
cd envs/dev
terraform init
terraform plan  -var-file=dev.tfvars
terraform apply -var-file=dev.tfvars
```

### Stage

```bash
cd envs/stage
terraform init
terraform plan  -var-file=stage.tfvars
terraform apply -var-file=stage.tfvars
```

### Prod

```bash
cd envs/prod
terraform init
terraform plan  -var-file=prod.tfvars
terraform apply -var-file=prod.tfvars
```

### Уничтожение ресурсов

```bash
terraform destroy -var-file=<env>.tfvars
```

## Различия конфигураций между окружениями

| Параметр | dev | stage | prod |
|---|---|---|---|
| `cores` | 2 | 4 | 8 |
| `memory` (ГБ) | 2 | 8 | 16 |
| `core_fraction` | 20 | 50 | 100 |
| `boot_disk_size` (ГБ) | 20 | 40 | 80 |
| `secondary_disk_size` (ГБ) | 10 | 50 | 200 |
| `secondary_disk_type` | network-hdd | network-ssd | network-ssd |
| `nat` | true | true | false |
| `preemptible` | true | false | false |
| `zone` | ru-central1-a | ru-central1-b | ru-central1-a |

Различия обеспечиваются исключительно через `*.tfvars`:
код модуля и окружений идентичен.

## Рекомендации по продуктивному использованию

- Хранить state удалённо (Yandex Object Storage + DynamoDB-совместимый
  lock) — добавить `backend "s3"` в `providers.tf` каждого окружения.
- Не коммитить реальные значения `cloud_id`, `folder_id`, `subnet_id`,
  приватные ключи. Файлы `*.tfvars` с секретами лучше держать вне репозитория
  или шифровать (sops, git-crypt).
