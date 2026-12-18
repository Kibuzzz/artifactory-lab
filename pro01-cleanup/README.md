# Pro 1. Retention: чистка старых версий

**Что делаем:** скрипт, который оставляет только 2 последние версии myapp,
остальные удаляет.

**Зачем:** хранилище не резиновое. В проде действуют правила retention:
«храним N последних версий, остальное удаляем».

## Подготовка

Опубликуйте версии 1.0.0–1.0.4 (повторите задание 11 с разными версиями).

## Задание

Откройте `cleanup.sh`. Получение и сортировка списка версий уже написаны.
ВПИШИТЕ два пропуска:

1. пароль;
2. HTTP-метод, которым удаляют ресурс (таблица методов — в `slides.html`).

Запустите, затем проверьте список версий командой:

```bash
curl -s -u admin:ВАШ_ПАРОЛЬ \
  http://localhost:8081/artifactory/api/storage/myapp-local/myapp/ | grep uri
```

## Результат

Остались только `1.0.3` и `1.0.4`.

**В отчёт:** скрипт и вывод проверочной команды.

> На macOS `head -n -2` не работает — поэтому количество строк
> считается через `$((total - KEEP))`. Разберите этот приём.

## Моё решение

В `myapp-local/myapp` я опубликовал версии с 1.0.0 по 1.0.4. Перед проверкой отдельно убрал тестовый каталог `1.0.1-checked` из задания 14.

### Список версий

Скрипт `versions.sh` из корня репозитория выбирает каталоги вида `X.Y.Z` и сравнивает части номера как целые числа. Например, 1.0.10 идёт после 1.0.9.

```bash
#!/usr/bin/env bash
set -euo pipefail
curl -fsS -u "admin:${ART_PASSWORD:?}" http://localhost:8081/artifactory/api/storage/myapp-local/myapp/ |
python3 -c '
import json, re, sys
versions = [c["uri"][1:] for c in json.load(sys.stdin)["children"] if c["folder"]]
for v in sorted((v for v in versions if re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+",v)),
                key=lambda v: tuple(map(int,v.split(".")))):
    print(v)'
```

### Очистка

Из пяти версий нужно было удалить первые три. В `cleanup.sh` я передал `head -n` разность `total - keep` и отправил DELETE для каждой выбранной версии. Если версий не больше двух, скрипт завершает работу до удаления.

```bash
#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
versions=$(../versions.sh)
keep=2
total=$(printf '%s\n' "$versions" | awk 'NF{n++}END{print n+0}')
echo "Найдено версий: $total, оставляем до $keep"
if (( total <= keep )); then exit 0; fi
printf '%s\n' "$versions" | head -n "$((total-keep))" | while read -r v; do
  curl -fsS -u "admin:$ART_PASSWORD" -X DELETE "http://localhost:8081/artifactory/myapp-local/myapp/$v/"
  echo "Удалено: $v"
done
```

### Проверка

```bash
./cleanup.sh
curl -fsS -u "admin:$ART_PASSWORD" \
  http://localhost:8081/artifactory/api/storage/myapp-local/myapp/ | grep uri
./cleanup.sh
```

После очистки API вернул только `1.0.3` и `1.0.4`. При повторном запуске скрипт нашёл две версии и сохранил обе.

```text
HTTP 201. Опубликовано: http://localhost:8081/artifactory/myapp-local/myapp/1.0.2/myapp-1.0.2.tar.gz
HTTP 201. Опубликовано: http://localhost:8081/artifactory/myapp-local/myapp/1.0.3/myapp-1.0.3.tar.gz
HTTP 201. Опубликовано: http://localhost:8081/artifactory/myapp-local/myapp/1.0.4/myapp-1.0.4.tar.gz
Найдено версий: 5, оставляем до 2
Удалено: 1.0.0
Удалено: 1.0.1
Удалено: 1.0.2
    "uri" : "/1.0.3",
    "uri" : "/1.0.4",
  "uri" : "http://localhost:8081/artifactory/api/storage/myapp-local/myapp"
Найдено версий: 2, оставляем до 2
```
