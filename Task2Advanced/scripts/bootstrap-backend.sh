#!/usr/bin/env bash
# bootstrap-backend.sh
# Одноразово создаёт S3-совместимый бакет в Yandex Object Storage
# под хранение Terraform-state для одного окружения.
#
# Запускается ЛОКАЛЬНО один раз на окружение, НЕ из CI.
# После этого terraform init в CI сможет использовать backend "s3".
#
# Требования:
#   - установлен yc CLI, выполнен `yc init`
#   - установлен aws CLI (для s3api)
#   - экспортированы:
#       AWS_ACCESS_KEY_ID     — static access key сервис-аккаунта
#       AWS_SECRET_ACCESS_KEY — static secret key сервис-аккаунта
#
# Использование:
#   ./bootstrap-backend.sh dev
#   ./bootstrap-backend.sh stage
#   ./bootstrap-backend.sh prod

set -euo pipefail

ENV_NAME="${1:?Укажите окружение: dev | stage | prod}"
BUCKET="future20-tfstate-${ENV_NAME}"
ENDPOINT="https://storage.yandexcloud.net"
REGION="ru-central1"

: "${AWS_ACCESS_KEY_ID:?AWS_ACCESS_KEY_ID не задан}"
: "${AWS_SECRET_ACCESS_KEY:?AWS_SECRET_ACCESS_KEY не задан}"

echo ">> Создаю бакет ${BUCKET}"
aws --endpoint-url "${ENDPOINT}" s3api create-bucket \
    --bucket "${BUCKET}" \
    --region "${REGION}" \
    --create-bucket-configuration LocationConstraint="${REGION}" || true

echo ">> Включаю версионирование"
aws --endpoint-url "${ENDPOINT}" s3api put-bucket-versioning \
    --bucket "${BUCKET}" \
    --versioning-configuration Status=Enabled

echo ">> Включаю шифрование (SSE-S3 / AES256)"
aws --endpoint-url "${ENDPOINT}" s3api put-bucket-encryption \
    --bucket "${BUCKET}" \
    --server-side-encryption-configuration '{
      "Rules": [{
        "ApplyServerSideEncryptionByDefault": { "SSEAlgorithm": "AES256" }
      }]
    }' || true

echo ">> Блокирую публичный доступ"
aws --endpoint-url "${ENDPOINT}" s3api put-public-access-block \
    --bucket "${BUCKET}" \
    --public-access-block-configuration \
        "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true" || true

echo ">> Готово. Bucket: s3://${BUCKET}"
