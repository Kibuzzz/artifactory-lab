# Задание 15. Поиск по хранилищу (AQL)

**Что делаем:** ищем артефакты запросом на языке AQL — как в SQL,
только по файлам хранилища.

**Зачем:** когда артефактов тысячи, искать их мышкой невозможно.
AQL-запросы используют в скриптах: «найди все файлы старше месяца»,
«найди все версии myapp».

## Шаг 1. Найдите все файлы myapp

```bash
cd ../task15-aql
```

ВПИШИТЕ пароль:

```bash
curl -s -u admin:____ -X POST \
  -H "Content-Type: text/plain" \
  -d 'items.find({"repo": "myapp-local", "name": {"$match": "myapp*"}})' \
  http://localhost:8081/artifactory/api/search/aql
```

Разбор запроса:
- `items.find({...})` — найти файлы;
- `"repo": "myapp-local"` — в нашем репозитории;
- `"$match": "myapp*"` — имя начинается с `myapp` (`*` — любые символы).

В ответе — массив `results` со всеми найденными файлами и их путями.

## Шаг 2. Найдите только версию 1.0.0

Измените запрос: замените условие по имени на условие по пути.
ВПИШИТЕ вместо `____`:

```bash
curl -s -u admin:ВАШ_ПАРОЛЬ -X POST \
  -H "Content-Type: text/plain" \
  -d 'items.find({"repo": "myapp-local", "path": {"$match": "____"}})' \
  http://localhost:8081/artifactory/api/search/aql
```

Подсказка: путь файла версии 1.0.0 начинается с `myapp/1.0.0`.
Не забудьте звёздочку в конце.

## Результат

Второй запрос возвращает ровно один файл — `myapp/1.0.0/myapp-1.0.0.tar.gz`.

**В отчёт:** ваш итоговый AQL-запрос.

## Моё решение

### Поиск по имени

```text
items.find({"repo":"myapp-local","name":{"$match":"myapp*"}})
```

Запрос вернул три файла, включая проверочную загрузку из задания 14.

| Путь | Размер, байт |
| --- | ---: |
| `myapp/1.0.0/myapp-1.0.0.tar.gz` | 402 |
| `myapp/1.0.1/myapp-1.0.1.tar.gz` | 412 |
| `myapp/1.0.1-checked/myapp-1.0.1.tar.gz` | 412 |

### Итоговый запрос AQL

Для поиска версии 1.0.0 я заменил фильтр по имени на фильтр по пути и сохранил запрос в `version.aql`.

```text
items.find({"repo":"myapp-local","path":{"$match":"myapp/1.0.0*"}})
```

```bash
curl -fsS -u "admin:${ART_PASSWORD:?}" \
  -H 'Content-Type: text/plain' --data-binary @version.aql \
  http://localhost:8081/artifactory/api/search/aql
```

В `results` остался один файл, `myapp/1.0.0/myapp-1.0.0.tar.gz`. Поле `range.total` равно 1.

```json
{
"results" : [ {
  "repo" : "myapp-local",
  "path" : "myapp/1.0.0",
  "name" : "myapp-1.0.0.tar.gz",
  "type" : "file",
  "size" : 402,
  "created" : "2026-12-17T16:35:47.582Z",
  "created_by" : "admin",
  "modified" : "2026-12-17T16:35:47.582Z",
  "modified_by" : "admin",
  "updated" : "2026-12-17T16:35:47.616Z"
} ],
"range" : {
  "start_pos" : 0,
  "end_pos" : 1,
  "total" : 1
}
}
```
