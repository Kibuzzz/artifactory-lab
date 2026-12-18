# Pro 8. Promotion: из dev в прод

**Что делаем:** заводим два репозитория — `myapp-dev-local` и
`myapp-prod-local` — и «промоутим» проверенную версию.

**Зачем:** в прод попадает тот же бинарник, что прошёл тесты, —
не пересборка. Пересобранный «тот же» артефакт может отличаться
(другой коммит, другие зависимости). Правило: **промоутим биты,
а не исходники**.

## Шаг 1. Создайте два репозитория

Через UI (как в задании 4), оба Generic: `myapp-dev-local`
и `myapp-prod-local`.

## Шаг 2. Опубликуйте версию в dev

```bash
cd ../task06-build-app   # там живёт myapp/
# соберите архив версии 1.2.0 (поменяйте VERSION и main.py), затем:
curl -u admin:ВАШ_ПАРОЛЬ -T myapp-1.2.0.tar.gz \
  http://localhost:8081/artifactory/myapp-dev-local/myapp/1.2.0/myapp-1.2.0.tar.gz
```

## Шаг 3. Промоутните в prod

В платной версии есть специальный API. В OSS делаем руками, но честно —
без пересборки: скачали из dev → загрузили в prod:

```bash
curl -u admin:ВАШ_ПАРОЛЬ -o promo.tar.gz \
  http://localhost:8081/artifactory/myapp-dev-local/myapp/1.2.0/myapp-1.2.0.tar.gz

curl -u admin:ВАШ_ПАРОЛЬ -T promo.tar.gz \
  http://localhost:8081/artifactory/myapp-prod-local/myapp/1.2.0/myapp-1.2.0.tar.gz
```

## Шаг 4. Докажите, что это тот же файл

```bash
shasum -a 256 promo.tar.gz
```

Сравните с checksums в ответе из шага 2. Совпали — промоушн честный.

## Результат

Версия 1.2.0 лежит в обоих репозиториях, sha256 совпадает.

**В отчёт:** суммы из dev и prod рядом. Ответ письменно: что плохого
в схеме «для прода пересоберём заново»?

## Моё решение

Я создал два локальных репозитория Generic. Скрипт `promote.sh` загрузил `myapp-1.2.0.tar.gz` в `myapp-dev-local`, скачал его как `promo.tar.gz` и сравнил с исходным файлом через `cmp`. Затем он отправил скачанный архив в `myapp-prod-local` без повторной сборки.

```bash
#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
file=myapp-1.2.0.tar.gz
base=http://localhost:8081/artifactory
path=myapp/1.2.0/$file
api(){ curl -fsS -u "admin:${ART_PASSWORD:?}" "$@"; }
api -T "../pro02-publish/$file" "$base/myapp-dev-local/$path" >dev.json
api -o promo.tar.gz "$base/myapp-dev-local/$path"
cmp "../pro02-publish/$file" promo.tar.gz
api -T promo.tar.gz "$base/myapp-prod-local/$path" >prod.json
for stage in dev prod; do
  api "$base/api/storage/myapp-$stage-local/$path" | jq -r '.checksums.sha256' >"$stage.sha256"
  echo "$stage $(cat "$stage.sha256")"
done
cmp dev.sha256 prod.sha256
test "$(shasum -a 256 promo.tar.gz | cut -d' ' -f1)" = "$(cat dev.sha256)"
```

### Сравнение SHA-256

```bash
./promote.sh
shasum -a 256 promo.tar.gz
```

| Источник | SHA-256 |
| --- | --- |
| `myapp-dev-local` | `5e8ff02c83321246ffca7804b85332481f407e39054a124be9e371e1b20e095a` |
| `myapp-prod-local` | `5e8ff02c83321246ffca7804b85332481f407e39054a124be9e371e1b20e095a` |
| `promo.tar.gz` | `5e8ff02c83321246ffca7804b85332481f407e39054a124be9e371e1b20e095a` |

Обе суммы из Storage API совпали с хешем скачанного архива.

### Почему нежелательна пересборка для prod

При повторной сборке может измениться версия зависимости или метка времени в архиве. Тогда в prod попадёт другой файл, а тесты проводились на предыдущем. Передача уже проверенного архива и сверка SHA-256 позволяют убедиться, что в обе среды попали одинаковые данные.
