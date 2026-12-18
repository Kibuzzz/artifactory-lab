# Лабораторная работа: JFrog Artifactory

[ДЗ 1. Базовый уровень](#дз-1-базовый-уровень) · [ДЗ 2. Задания Pro](#дз-2-задания-pro)

В каждом задании после инструкции преподавателя идёт раздел «Моё решение». В нём приведены команды, результаты проверок и требуемые скриншоты. Команды запускаются из папки соответствующего задания. В task03 задаётся переменная `ART_PASSWORD` для последующих запросов.

[Исходный репозиторий](https://github.com/vladoky/artifactory-lab-students/tree/2d0aabcf80079340dd1a598292f8c48ec0d40d64) · Материалы занятия в `slides.html`

## ДЗ 1. Базовый уровень

| Папка | Тема |
|---|---|
| [`task01-run`](task01-run/README.md) | Запуск стенда |
| [`task02-health`](task02-health/README.md) | Проверка готовности |
| [`task03-login`](task03-login/README.md) | Вход в интерфейс, смена пароля |
| [`task04-repo-ui`](task04-repo-ui/README.md) | Создание репозитория в интерфейсе |
| [`task05-repo-api`](task05-repo-api/README.md) | Список репозиториев через API |
| [`task06-build-app`](task06-build-app/README.md) | Приложение и архив |
| [`task07-upload`](task07-upload/README.md) | Публикация артефакта |
| [`task08-ui-artifact`](task08-ui-artifact/README.md) | Артефакт в интерфейсе |
| [`task09-download`](task09-download/README.md) | Скачивание |
| [`task10-verify`](task10-verify/README.md) | Проверка целостности (sha256) |
| [`task11-new-version`](task11-new-version/README.md) | Выпуск версии 1.0.1 |
| [`task12-file-info`](task12-file-info/README.md) | Паспорт артефакта через API |
| [`task13-pipe`](task13-pipe/README.md) | Конвейер: достаём sha256 |
| [`task14-checksum`](task14-checksum/README.md) | Загрузка с проверкой суммы |
| [`task15-aql`](task15-aql/README.md) | Поиск по хранилищу (AQL) |

## ДЗ 2. Задания Pro

| Папка | Тема |
|---|---|
| [`pro01-cleanup`](pro01-cleanup/README.md) | Retention: чистка старых версий |
| [`pro02-publish`](pro02-publish/README.md) | Полноценный скрипт публикации |
| [`pro03-deploy`](pro03-deploy/README.md) | Скрипт деплоя последней версии |
| [`pro04-permissions`](pro04-permissions/README.md) | Права доступа |
| [`pro05-secrets`](pro05-secrets/README.md) | Пароли вне кода (env, .netrc) |
| [`pro06-remote`](pro06-remote/README.md) | Remote-репозиторий и кэш |
| [`pro07-virtual`](pro07-virtual/README.md) | Virtual-репозиторий |
| [`pro08-promotion`](pro08-promotion/README.md) | Promotion: из dev в прод |
| [`pro09-pipeline`](pro09-pipeline/README.md) | Мини-CI/CD: publish + deploy |
| [`pro10-ci`](pro10-ci/README.md) | GitHub Actions |

<details>
<summary>Инструкции преподавателя и шкала оценивания</summary>

**Что делаем:** поднимаем свой менеджер артефактов и учимся работать
с ним из командной строки: публиковать, скачивать, проверять,
автоматизировать.

## Как работать

1. Задания лежат в папках `task01-...` … `task15-...`.
   Выполняйте **по порядку** — каждое опирается на предыдущее.
2. В каждой папке свой `README.md` с подробными шагами. Команды даны
   целиком; иногда есть пропуск `____` или пометка **ВПИШИТЕ** — туда
   подставьте своё значение (пароль, версию, одно слово).
3. `pro01`…`pro10` — задания повышенной сложности для тех, кто закончил
   базу. Там скрипты дописываются самостоятельнее.
4. По каждому заданию в конце написано, что сдать в отчёт
   (скриншот или вывод команды).

## Подготовка исходного стенда

```bash
git clone https://github.com/vladoky/artifactory-lab-students.git
cd artifactory-lab-students
```

Дальше — в `task01-run/README.md`.

## Оценка

дз1 

1 задача - 1 балла

2 задачи - 2 балла

3 - 3

4 - 4

5 - 5

6 - 6

7 - 6

8 - 7

9 - 7

10 - 8

11 - 8

12 - 9

13 - 9

14 - 10

15 - 10

дз2


1 задача - 2 балла

2 задачи - 4 балла

3 - 5

4 - 6

5 - 7

6 - 8

7 - 8

8 - 9

9 - 9

10 - 10


## Если что-то не работает

- Стенд долго стартует — нормально до 3–7 минут: `docker compose logs -f`.
- UI не открывается, хотя API жив — проверьте, что в `docker-compose.yml`
  есть строка `JF_JFCONNECT_ENABLED: "false"` (сервис JFConnect в некоторых
  окружениях ломает загрузку интерфейса).
- `401 Unauthorized` — не тот пароль (нужен заданный при первом входе).
- `400 ... Artifactory Pro` — функция только в платной версии, нормально.
- Начать заново: `docker compose down -v && docker compose up -d`.

</details>
