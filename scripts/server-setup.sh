#!/usr/bin/env bash
# Разовая подготовка сервера, от root. Повторный запуск безопасен.
# Использование: server-setup.sh "<публичный SSH-ключ для деплоя>"
set -euo pipefail

readonly APP_USER=wazzupjohnny
readonly APP_DIR=/opt/wazzupjohnny
readonly DEPLOY_KEY=${1:?передайте публичный ключ}

id "$APP_USER" >/dev/null 2>&1 || useradd --create-home --shell /bin/bash "$APP_USER"
usermod -aG docker "$APP_USER"
install -d -o "$APP_USER" -g "$APP_USER" -m 750 "$APP_DIR"

ssh_dir=/home/$APP_USER/.ssh
install -d -o "$APP_USER" -g "$APP_USER" -m 700 "$ssh_dir"
touch "$ssh_dir/authorized_keys"
grep -qxF "$DEPLOY_KEY" "$ssh_dir/authorized_keys" || echo "$DEPLOY_KEY" >> "$ssh_dir/authorized_keys"
chown "$APP_USER:$APP_USER" "$ssh_dir/authorized_keys"
chmod 600 "$ssh_dir/authorized_keys"

if [ ! -f "$APP_DIR/.env" ]; then
  umask 077
  printf 'SECRET_KEY=%s\nDB_PASSWORD=%s\n' "$(openssl rand -hex 32)" "$(openssl rand -hex 24)" > "$APP_DIR/.env"
  chown "$APP_USER:$APP_USER" "$APP_DIR/.env"
fi

docker network inspect edge >/dev/null 2>&1 || docker network create edge
echo "Готово: $APP_DIR"
