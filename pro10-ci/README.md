# Pro 10. Настоящий CI: GitHub Actions

**Что делаем:** переносим наш пайплайн из bash в GitHub Actions — сервис,
который сам запускает сборку при каждом push.

**Зачем:** пока вы запускали `publish.sh` руками. В жизни это делает
CI-сервер на каждый коммит. Файл-пайплайн лежит в репозитории
в `.github/workflows/`.

## Задание

Откройте `publish.yml`. Это workflow: при push в ветку main он собирает
архив и публикует его в Artifactory. ВПИШИТЕ три пропуска
(вы всё это уже делали руками):

1. команду упаковки каталога в архив;
2. флаг curl для загрузки файла;
3. код успешной загрузки.

Обратите внимание, откуда берутся адрес сервера и пароль: их кладут
в **Settings → Secrets** репозитория, а в workflow они подставляются
как `${{ secrets.ART_PASSWORD }}` — пароль никогда не хранят в коде
(вспомните pro05).

## Как это работает

- `on: push` — триггер: запуск при каждом пуше;
- `runs-on` — на какой машине выполняется;
- `steps` — те же шаги, что вы делали в терминале.

Проверить по-настоящему можно, если преподаватель выдал адрес
общего стенда: заполните Secrets и запушьте. Без сервера —
достаточно корректно заполненного файла.

## Результат

**В отчёт:** готовый `publish.yml`. Ответ письменно: чем запуск
пайплайна в CI отличается от запуска `publish.sh` на своём ноутбуке
(подумайте про воспроизводимость и «у меня работало»)?

## Моё решение

В [publish.yml](publish.yml) я настроил сборку при push в ветку `main`. Номер запуска записывается в `VERSION` и входит в имя архива. Команда `curl -T` отправляет файл в Artifactory. Шаг завершается успешно при HTTP 201.

```yaml
name: publish
on:
  push:
    branches: [main]
permissions:
  contents: read
jobs:
  build-and-publish:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Подготовить приложение
        run: |
          mkdir myapp
          cp "pro02-publish/myapp/main.py" myapp/
          echo "$GITHUB_RUN_NUMBER" > myapp/VERSION
      - name: Упаковать артефакт
        run: tar -czf "myapp-$GITHUB_RUN_NUMBER.tar.gz" -C myapp .
      - name: Опубликовать в Artifactory
        env:
          ART_URL: ${{ secrets.ART_URL }}
          ART_USER: ${{ secrets.ART_USER }}
          ART_PASSWORD: ${{ secrets.ART_PASSWORD }}
        run: |
          set -euo pipefail
          file="myapp-$GITHUB_RUN_NUMBER.tar.gz"
          code=$(curl -sS -o /dev/null -w '%{http_code}' \
            -u "${ART_USER:?}:${ART_PASSWORD:?}" -T "$file" \
            "${ART_URL:?}/myapp-local/myapp/$GITHUB_RUN_NUMBER/$file")
          echo "HTTP $code"
          test "$code" = 201
```

### Проверка

На локальном стенде я выполнил команды сборки и публикации с тестовым номером запуска 1. В [выводе проверки](local.txt) первая строка показывает HTTP-код загрузки, вторая содержит значение `VERSION` из архива.

```text
HTTP 201
1
```

Облачный запуск не проводился. Для такого запуска файл нужно разместить в `.github/workflows/publish.yml` и задать секреты `ART_URL`, `ART_USER` и `ART_PASSWORD`. Адрес `ART_URL` должен включать путь `/artifactory` и быть доступен исполнителю GitHub Actions. На облачной машине `localhost` указывает на саму эту машину.

### Чем CI отличается от запуска на ноутбуке

GitHub Actions получает конкретный коммит и выполняет описанные в YAML шаги в отдельной среде. Журнал позволяет проверить, какой коммит собрали и на каком шаге возникла ошибка. На ноутбуке результат может зависеть от незакоммиченных изменений, оставшихся файлов и локальных настроек. Для воспроизводимости в CI также стоит фиксировать версии инструментов и зависимостей.
