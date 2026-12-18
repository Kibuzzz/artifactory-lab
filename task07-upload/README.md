# Задание 7. Публикация артефакта

**Что делаем:** загружаем архив в Artifactory готовым скриптом — нужно
только вписать пароль.

**Зачем:** это главное действие всей лабораторной — публикация (upload)
артефакта в хранилище.

## Шаг 1. Скопируйте архив из задания 6

```bash
cd ../task07-upload
cp ../task06-build-app/myapp-1.0.0.tar.gz .
```

## Шаг 2. Впишите пароль в скрипт

Откройте файл `upload.sh` в редакторе и ВПИШИТЕ свой пароль:

```bash
PASSWORD="____"
```

после знака `=` в кавычках вместо `____`.

## Шаг 3. Запустите скрипт

```bash
chmod +x upload.sh
./upload.sh
```

(`chmod +x` делает файл исполняемым — нужно один раз.)

## Шаг 4. Разберите ответ сервера

Если всё хорошо, придёт JSON, например:

```json
{
  "repo" : "myapp-local",
  "path" : "/myapp/1.0.0/myapp-1.0.0.tar.gz",
  "size" : "208",
  "checksums" : { "sha1" : "...", "md5" : "...", "sha256" : "..." }
}
```

Artifactory сам посчитал контрольные суммы при загрузке.

## Результат

Файл опубликован по адресу `myapp-local/myapp/1.0.0/`.

**В отчёт:** JSON из ответа сервера.

## Если не получилось

- `401` — неверный пароль в `upload.sh`;
- `404` — репозиторий не создан, вернитесь к заданию 4;
- `No such file` — забыли шаг 1 (архив не в этой папке).

## Моё решение

Скрипт `upload.sh` берёт `myapp-1.0.0.tar.gz` из папки `task06-build-app` и отправляет его в `myapp-local` методом PUT. Без аргументов он публикует версию 1.0.0.

```bash
#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
version=${1:-1.0.0}
file=myapp-$version.tar.gz
curl -fsS -u "admin:${ART_PASSWORD:?}" -T "../task06-build-app/$file" \
  "http://localhost:8081/artifactory/myapp-local/myapp/$version/$file"
```

### Результат публикации

```bash
./upload.sh
```

Artifactory сохранил файл размером 402 байта в каталоге `myapp/1.0.0`. В ответе сервера указаны пользователь `admin` и три контрольные суммы.

```json
{
  "repo" : "myapp-local",
  "path" : "/myapp/1.0.0/myapp-1.0.0.tar.gz",
  "created" : "2026-12-17T16:35:47.582Z",
  "createdBy" : "admin",
  "downloadUri" : "http://localhost:8081/artifactory/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz",
  "mimeType" : "application/x-gzip",
  "size" : "402",
  "checksums" : {
    "sha1" : "0d7023632fa512382b8c3cbe931be87a5233f245",
    "md5" : "c9a58c82c099f04fa5ece797eba8081c",
    "sha256" : "46bd8b805ac94251d5e81624c9f84faa621da8a547afa7dedbafbf05d83f1ecf"
  },
  "originalChecksums" : {
    "sha256" : "46bd8b805ac94251d5e81624c9f84faa621da8a547afa7dedbafbf05d83f1ecf"
  },
  "uri" : "http://localhost:8081/artifactory/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz"
}
```
