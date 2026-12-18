# Задание 1. Запуск стенда

**Что делаем:** поднимаем Artifactory из готового compose-файла.

**Зачем:** всё занятие проходит на этом стенде. Пока он не запущен,
дальше двигаться нельзя.

## Шаг 1. Проверьте, что Docker работает

Откройте терминал и выполните:

```bash
docker version
```

- Если видите версии клиента и сервера — всё хорошо.
- Если ошибка — запустите Docker Desktop (или `colima start`) и повторите.

## Шаг 2. Перейдите в корень репозитория

```bash
cd artifactory-lab-students
```

Убедитесь, что вы на месте — рядом должен лежать `docker-compose.yml`:

```bash
ls docker-compose.yml
```

## Шаг 3. Запустите стенд

```bash
docker compose up -d
```

Команда поднимет два контейнера: `artifactory` и `artifactory-postgres`
(Artifactory хранит свои данные в базе PostgreSQL — откройте
`docker-compose.yml` и найдите, как приложение узнаёт про базу:
переменные `JF_SHARED_DATABASE_*`).

## Шаг 4. Проверьте, что контейнеры запущены

```bash
docker compose ps
```

## Результат

В выводе две строки: `artifactory` и `artifactory-postgres`, статус `Up`.

**В отчёт:** вывод `docker compose ps`.

## Если не получилось

- `ports are not available` — порты 8081/8082 заняты. Скажите преподавателю
  или поменяйте левую часть портов в `docker-compose.yml` на `18081`/`18082`.
- Образ скачивается долго — это нормально, он ~1.5 ГБ.

## Моё решение

В `docker-compose.yml` переменная `JF_SHARED_DATABASE_URL` задаёт адрес `jdbc:postgresql://postgres:5432/artifactory`. Имя `postgres` совпадает с именем сервиса базы данных. Контейнер Artifactory подключается к нему по внутренней сети Docker.

В `compose.local.yml` я ограничил доступ к портам 8081 и 8082 локальным компьютером и отключил автоматический перезапуск контейнеров.

```yaml
services:
  postgres:
    restart: "no"
  artifactory:
    restart: "no"
    ports: !override
      - "127.0.0.1:8081:8081"
      - "127.0.0.1:8082:8082"
```

```bash
docker compose -p hse-artlab -f ../docker-compose.yml -f compose.local.yml up -d
docker compose -p hse-artlab -f ../docker-compose.yml -f compose.local.yml ps
```

В выводе `docker compose ps` оба контейнера имеют статус `Up` и прошли проверку готовности (`healthy`).

```text
NAME                   IMAGE                                                   COMMAND                  SERVICE       CREATED          STATUS                    PORTS
artifactory            releases-docker.jfrog.io/jfrog/artifactory-oss:latest   "/usr/local/bin/fips…"   artifactory   14 minutes ago   Up 14 minutes (healthy)   127.0.0.1:8081-8082->8081-8082/tcp
artifactory-postgres   postgres:16-alpine                                      "docker-entrypoint.s…"   postgres      14 minutes ago   Up 14 minutes (healthy)   5432/tcp
```
