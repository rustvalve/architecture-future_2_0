# Task2Advanced — CI/CD для Terraform с удалённым state

Автоматизация развёртывания инфраструктуры через GitHub Actions
с хранением Terraform-state в S3-совместимом объектном хранилище
(Yandex Object Storage; так же работает с Minio и AWS S3 —
меняется только endpoint и креды).

Локально state **не хранится** — `backend "s3"` объявлен во всех
окружениях, а `*.tfstate*` находятся в `.gitignore`.

## Структура

```
Task2Advanced/
├── .github/workflows/terraform.yml   # GitHub Actions pipeline
├── scripts/
│   └── bootstrap-backend.sh          # одноразовое создание бакета под state
├── terraform/
│   ├── modules/
│   │   └── vm/                       # переиспользуемый модуль ВМ
│   │       ├── main.tf
│   │       ├── variables.tf
│   │       └── outputs.tf
│   └── envs/
│       ├── dev/
│       │   ├── providers.tf          # backend "s3" → future20-tfstate-dev
│       │   ├── main.tf
│       │   ├── variables.tf
│       │   ├── outputs.tf
│       │   └── dev.tfvars
│       ├── stage/                    # аналогично, свой бакет
│       └── prod/                     # аналогично, свой бакет
├── .gitignore
└── README.md
```

## Удалённый state

Каждое окружение пишет свой state в отдельный бакет:

| Окружение | Bucket | Key |
|---|---|---|
| dev | `future20-tfstate-dev` | `envs/dev/terraform.tfstate` |
| stage | `future20-tfstate-stage` | `envs/stage/terraform.tfstate` |
| prod | `future20-tfstate-prod` | `envs/prod/terraform.tfstate` |

**Блокировка state** — через S3-native locking (`use_lockfile = true`,
Terraform ≥ 1.10). Если используется более старая версия Terraform или
нужен строгий lock — включается блокировка через YDB (DocumentAPI,
S3-совместимый DynamoDB) c указанием `dynamodb_table` в
`-backend-config`.

Endpoint прописан в коде (`storage.yandexcloud.net`).
**Секреты в коде не хранятся** — ключи доступа к бакету и токен YC
передаются через переменные окружения / GitHub Secrets.

### Как перейти на Minio или AWS S3

В `providers.tf` окружения поменять только:

```hcl
backend "s3" {
  endpoints = { s3 = "https://minio.my-domain.local" }
  bucket    = "tfstate-dev"
  key       = "envs/dev/terraform.tfstate"
  region    = "us-east-1"
  ...
}
```

Остальные настройки (`skip_*`, `use_lockfile`) одинаково работают для
Minio / Yandex Object Storage. Для AWS S3 все `skip_*` можно убрать.

## Первичная инициализация бакета

Выполняется **один раз** локально силами администратора облака —
CI не должен иметь прав на создание собственного state-бакета.

```bash
export AWS_ACCESS_KEY_ID=...          # static key сервис-аккаунта
export AWS_SECRET_ACCESS_KEY=...
./scripts/bootstrap-backend.sh dev
./scripts/bootstrap-backend.sh stage
./scripts/bootstrap-backend.sh prod
```

Скрипт создаёт бакет, включает versioning (history state-файла),
SSE-S3 шифрование и блокирует публичный доступ.

## GitHub Actions pipeline

Файл: `.github/workflows/terraform.yml`.

Триггеры:
- `pull_request` на `Task2Advanced/terraform/**` → **lint + plan** (в `dev`).
- `workflow_dispatch` с выбором `environment` (`dev`/`stage`/`prod`)
  и `action` (`plan`/`apply`/`destroy`) → запуск нужного шага.

Jobs:

| Job | Когда | Что делает |
|---|---|---|
| `lint` | всегда | `terraform fmt -check -recursive`, `terraform validate` (без backend) по всем окружениям |
| `plan` | PR или manual `plan` | `terraform init` → `terraform plan -var-file=<env>.tfvars`, артефакт `tfplan.binary`, комментарий с планом в PR |
| `apply` | manual `apply` | Требует approval через GitHub Environment. `terraform apply -auto-approve -var-file=<env>.tfvars` |
| `destroy` | manual `destroy` | Требует approval. `terraform destroy -auto-approve -var-file=<env>.tfvars` |

### Approval-кнопка

Approval реализован через **GitHub Environments**. В настройках
репозитория (`Settings → Environments`) создать окружения
`dev`, `stage`, `prod` и для `stage` / `prod` включить
**Required reviewers**. При запуске `apply` / `destroy` workflow
будет ждать ручного подтверждения.

### Запуск

1. **Plan** (автоматически):
   - открыть PR, изменяющий что-либо в `Task2Advanced/terraform/**`;
   - в PR появится комментарий с результатом `terraform plan`.
2. **Apply** (вручную):
   - `Actions` → `Terraform` → `Run workflow`;
   - выбрать `environment: stage`, `action: apply`;
   - approver подтверждает запуск в вкладке `Environments`.
3. **Destroy** — аналогично apply, но `action: destroy`.

### Изоляция окружений

- Каждое окружение — отдельный бакет для state.
- Каждое окружение — отдельный GitHub Environment с собственным
  набором secrets и своими required reviewers.
- В `concurrency` группа привязана к `environment` — параллельные
  запуски на один и тот же env выстраиваются в очередь и не
  конфликтуют за state-lock.
- `permissions:` у workflow минимальные (`contents: read`,
  `pull-requests: write` только для комментариев PR).

## Необходимые GitHub Secrets

Задаются на уровне каждого Environment (не repository-wide):

| Secret | Назначение |
|---|---|
| `YC_TOKEN` | OAuth/IAM-токен Yandex Cloud для провайдера `yandex` |
| `TF_STATE_ACCESS_KEY` | `AWS_ACCESS_KEY_ID` для доступа к S3-бакету со state |
| `TF_STATE_SECRET_KEY` | `AWS_SECRET_ACCESS_KEY` для того же |

Сервис-аккаунт, которому принадлежит static key, должен иметь:
- на state-бакете — `storage.editor` (только на свой бакет);
- на folder окружения — `compute.admin` + `vpc.user`
  (или более узкий набор под конкретные ресурсы модуля).

Сервис-аккаунты **разные** для dev / stage / prod — это основной
механизм изоляции на уровне облака.

## Безопасность

- Никаких секретов в коде и в `*.tfvars` — всё через GitHub Secrets
  и переменные окружения.
- State-бакеты приватные, versioning + SSE включены bootstrap-скриптом.
- Prod-env в GitHub имеет required reviewers — apply без approval
  невозможен.
- `terraform fmt` + `validate` гоняются на каждом PR.
- Workflow не имеет `write` прав на репозиторий, кроме комментариев
  в PR.
- `.gitignore` блокирует случайный коммит `.terraform/`, `*.tfstate`,
  `tfplan.*`.

## Локальный запуск (для отладки)

Локально можно подключаться к тому же удалённому state — state
**никогда** не хранится на диске разработчика дольше, чем нужно.

```bash
cd Task2Advanced/terraform/envs/dev
export AWS_ACCESS_KEY_ID=...
export AWS_SECRET_ACCESS_KEY=...
export YC_TOKEN=...

terraform init
terraform plan  -var-file=dev.tfvars
# apply из локали — только в dev; в stage/prod только через CI
terraform apply -var-file=dev.tfvars
```

## Чек-лист соответствия требованиям

- [x] Terraform backend — S3-совместимое хранилище (Yandex Object Storage).
- [x] State нигде не хранится локально (`.gitignore` + backend во всех env).
- [x] Pipeline с шагами `terraform init` / `plan` / `apply`.
- [x] `apply` — по approval (GitHub Environment required reviewers) и по кнопке (`workflow_dispatch`).
- [x] Изоляция окружений: отдельные бакеты, отдельные GitHub Environments, отдельные секреты, concurrency-группы.
- [x] Секреты — только через GitHub Secrets / переменные окружения, не в коде.
- [x] Разные `*.tfvars` для разных окружений, передаются в `-var-file`.
