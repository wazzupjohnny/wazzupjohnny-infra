#!/usr/bin/env bash
# Выкатывает образ API. Вызывается из GitHub Actions репозитория wazzupjohnny-api.
# Ждёт: API_IMAGE, REGISTRY_USER, REGISTRY_TOKEN.
set -euo pipefail
cd "$(dirname "$0")/.."

exec 9>.deploy.lock
flock -w 600 9

previous=$(grep '^API_IMAGE=' .env | cut -d= -f2- || true)

set_image() {
  { grep -v '^API_IMAGE=' .env || true; echo "API_IMAGE=$1"; } > .env.tmp
  chmod 600 .env.tmp
  mv .env.tmp .env
}

if [ -n "$(docker compose ps --quiet db 2>/dev/null)" ]; then
  ./scripts/backup-db.sh
fi

image=$API_IMAGE
unset API_IMAGE # дальше compose читает образ только из .env
echo "$REGISTRY_TOKEN" | docker login ghcr.io -u "$REGISTRY_USER" --password-stdin
trap 'docker logout ghcr.io >/dev/null' EXIT

set_image "$image"
if docker compose up -d --wait --wait-timeout 180; then
  echo "Готово: $image"
  exit 0
fi

docker compose logs --tail 80 api
if [ -n "$previous" ]; then
  echo "API не поднялся, возвращаю $previous"
  set_image "$previous"
  docker compose up -d --wait --wait-timeout 180
fi
exit 1
