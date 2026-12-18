# Pro 2. publish.sh — настоящий скрипт публикации

**Что делаем:** собираем в один скрипт всё, что делали руками в заданиях
6–14: упаковка, загрузка, проверка результата.

## Задание

Откройте `publish.sh`. ВПИШИТЕ три пропуска:

1. пароль;
2. команду упаковки каталога `myapp` в архив (задание 6);
3. HTTP-код успешной загрузки (подсказка: вы видели его в задании 14,
   и это не 200).

## Проверка

```bash
chmod +x publish.sh
./publish.sh 1.1.0
```

Должно напечатать «Опубликовано». А теперь намеренно испортите пароль
и запустите ещё раз: скрипт обязан честно написать про ошибку и выйти
с ненулевым кодом (`echo $?` — должно быть 1). Верните пароль.

## Бонус (необязательно)

Добавьте в конец обратное скачивание и сверку sha256 (задания 9–10) —
тогда скрипт сам доказывает, что артефакт доехал целым.

## Результат

**В отчёт:** скрипт и вывод успешного запуска.

## Моё решение

Я передал скрипту версию `1.1.0`. Он скопировал `myapp/main.py` во временную папку, записал номер релиза в `VERSION` и упаковал оба файла. Номер из аргумента используется в имени архива и в пути загрузки.

### Приложение

```python
from pathlib import Path
print('hello from myapp v' + Path(__file__).with_name('VERSION').read_text().strip())
```

### `publish.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
VERSION=${1:?Передайте версию}
[[ $VERSION =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || exit 2
PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"
file="myapp-$VERSION.tar.gz"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/myapp"
cp myapp/main.py "$work/myapp/"
echo "$VERSION" > "$work/myapp/VERSION"
COPYFILE_DISABLE=1 tar -czf "$file" -C "$work/myapp" .
url="http://localhost:8081/artifactory/myapp-local/myapp/$VERSION/$file"
code=$(curl -sS -u "admin:$PASSWORD" -o /dev/null -w '%{http_code}' -T "$file" "$url")
if [[ $code != 201 ]]; then echo "Ошибка публикации: HTTP $code" >&2; exit 1; fi
echo "HTTP $code. Опубликовано: $url"
```

### Проверка

```bash
./publish.sh 1.1.0
```

С правильным паролем сервер принял `myapp-1.1.0.tar.gz` и вернул HTTP 201. При повторном запуске с неверным паролем сервер вернул HTTP 401, а скрипт завершился с кодом 1.

```text
HTTP 201. Опубликовано: http://localhost:8081/artifactory/myapp-local/myapp/1.1.0/myapp-1.1.0.tar.gz
Ошибка публикации: HTTP 401
Код выхода: 1
```
