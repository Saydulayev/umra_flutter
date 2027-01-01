#!/bin/bash
# Публикует страницу приглашения и правила базы в интернете.
# Приложение и магазины не затрагивает. Перед каждым запуском спрашивает.
set -euo pipefail
cd "$(dirname "$0")"

PROJECT=umra-guide-8ba28
# Адрес страницы, он же в firebase.json и InviteServer.firebase.
SITE=umraguide

echo "Проект: $PROJECT"
echo "1. База Firestore во Франкфурте, если её ещё нет"
echo "2. Правила и индексы базы"
echo "3. Вход без имени и пароля"
echo "4. Страница https://$SITE.web.app/i/ и её копия на прежнем адресе"
read -r -p "Чтобы опубликовать, введите имя проекта: " answer
[ "$answer" = "$PROJECT" ] || { echo "Ничего не опубликовано."; exit 1; }

# Место новой базы берётся из firebase.json, потом его не поменять.
# Страница последней: к этому времени база уже закрыта правилами.
firebase deploy --project "$PROJECT" --only firestore
firebase firestore:databases:update "(default)" --project "$PROJECT" --delete-protection ENABLED
firebase deploy --project "$PROJECT" --only auth
firebase deploy --project "$PROJECT" --only hosting
# По первым отправленным ссылкам люди приходят на прежний адрес.
firebase hosting:clone "$SITE:live" "$PROJECT:live" --project "$PROJECT"
