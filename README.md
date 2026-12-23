# wazzupjohnny-infra

Прод бэкенда [wazzupjohnny.ru](https://wazzupjohnny.ru). Фронтенд живёт на GitHub Pages.

```
api.wazzupjohnny.ru, admin.wazzupjohnny.ru → nginx сервера (TLS) → сеть edge → gateway → api (Django) → db
                                                               └→ /media/ с диска
```

| Файл | Зачем |
|---|---|
| `compose.yml` | сервисы `gateway`, `api`, `db` |
| `nginx/gateway/default.conf` | медиафайлы, прокси в API, лимит на вход в админку |
| `nginx/edge.conf` | блок для общего nginx сервера (репозиторий `amplitude-infra`) |
| `scripts/server-setup.sh` | разовая подготовка сервера: пользователь, ключ, секреты |
| `scripts/deploy.sh` | дамп базы, новый образ, откат, если API не поднялся |
| `scripts/backup-db.sh` | дамп базы, хранит 14 последних |

## Первый запуск

1. На сервере от root: `scripts/server-setup.sh "<публичный ключ>"`.
2. Секреты организации: `SERVER_HOST`, `SERVER_USER`, `SERVER_SSH_KEY`.
3. Деплой этого репозитория, затем `wazzupjohnny-api`.
4. В `/opt/wazzupjohnny`:
   `docker compose exec api python manage.py import_content` и
   `docker compose exec api python manage.py createsuperuser`.
5. Имена `api` и `admin` в сертификате и блок `nginx/edge.conf` в общем nginx.
