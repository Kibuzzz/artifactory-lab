# Задание 12. Паспорт артефакта

**Что делаем:** запрашиваем у API всю информацию о файле.

**Зачем:** у каждого артефакта в Artifactory есть «паспорт»: размер,
контрольные суммы, кто и когда загрузил. Это основа аудита — всегда можно
ответить «кто привёз этот файл и когда».

## Шаг 1. Запросите информацию

```bash
cd ../task12-file-info
```

ВПИШИТЕ пароль:

```bash
curl -s -u admin:____ \
  http://localhost:8081/artifactory/api/storage/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz
```

## Шаг 2. Найдите в ответе

- `size` — размер в байтах;
- `createdBy` — кто загрузил;
- `created` — когда;
- `checksums` — три контрольные суммы;
- `downloadUri` — ссылка для скачивания (её вы уже использовали в задании 9).

## Шаг 3. Запросите информацию о папке

Тот же endpoint работает и для папок:

```bash
curl -s -u admin:ВАШ_ПАРОЛЬ \
  http://localhost:8081/artifactory/api/storage/myapp-local/myapp/
```

В ответе — список `children`: ваши версии `1.0.0` и `1.0.1`.
Этот список пригодится в pro-заданиях.

## Результат

Вы умеете получать информацию о любом файле и папке в хранилище.

**В отчёт:** JSON «паспорта» файла из шага 1.

## Моё решение

```bash
curl -fsS -u "admin:${ART_PASSWORD:?}" \
  http://localhost:8081/artifactory/api/storage/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz
```

Пользователь `admin` загрузил файл размером 402 байта 17 декабря 2026 года в 16:35:47 UTC. Поле `downloadUri` содержит адрес для скачивания. В `checksums` указаны SHA-1, MD5 и SHA-256.

```json
{
  "repo" : "myapp-local",
  "path" : "/myapp/1.0.0/myapp-1.0.0.tar.gz",
  "created" : "2026-12-17T16:35:47.582Z",
  "createdBy" : "admin",
  "lastModified" : "2026-12-17T16:35:47.582Z",
  "modifiedBy" : "admin",
  "lastUpdated" : "2026-12-17T16:35:47.616Z",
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
  "uri" : "http://localhost:8081/artifactory/api/storage/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz"
}
```

### Содержимое каталога

```bash
curl -fsS -u "admin:$ART_PASSWORD" http://localhost:8081/artifactory/api/storage/myapp-local/myapp/ | jq .children
```

В массиве `children` обе записи имеют признак `folder: true`.

```json
[
  {
    "uri": "/1.0.0",
    "folder": true
  },
  {
    "uri": "/1.0.1",
    "folder": true
  }
]
```
