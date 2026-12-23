#!/usr/bin/env bash
# Дамп базы в backups/. Хранит 14 последних.
set -euo pipefail
cd "$(dirname "$0")/.."

readonly KEEP=14
umask 077
mkdir -p backups

file="backups/db-$(date +%Y%m%d-%H%M%S).dump"
docker compose exec -T db pg_dump -U wazzupjohnny -Fc wazzupjohnny > "$file.part"
mv "$file.part" "$file"

find backups -name 'db-*.dump' | sort -r | tail -n +$((KEEP + 1)) | xargs -r rm --
echo "Сохранено: $file"
