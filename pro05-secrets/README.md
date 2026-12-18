# Pro 5. Секреты: убираем пароль из скриптов

**Что делаем:** избавляемся от пароля в открытом виде в файлах.

**Зачем:** скрипт с паролем нельзя ни коммитить в git, ни показывать
коллегам. Пароль должен жить отдельно от кода.

## Способ 1. Переменная окружения

Поменяйте в своём `publish.sh` строку с паролем на:

```bash
PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"
```

Теперь скрипт не запустится без переменной. Запуск:

```bash
export ART_PASSWORD='ВАШ_ПАРОЛЬ'
./publish.sh 1.2.0
```

Пароль живёт в сессии терминала, а не в файле.

## Способ 2. Файл ~/.netrc

curl умеет сам брать логин/пароль из файла `~/.netrc`:

```bash
cat > ~/.netrc <<EOF
machine localhost
login admin
password ВАШ_ПАРОЛЬ
EOF
chmod 600 ~/.netrc
```

`chmod 600` обязателен: curl откажется читать файл, если он доступен
другим пользователям.

Теперь вместо `-u admin:пароль` можно писать просто `-n`:

```bash
curl -n http://localhost:8081/artifactory/api/repositories
```

## Задание

1. Переведите свой `publish.sh` на переменную окружения, проверьте
   запуск с `export` и ошибку без него.
2. Настройте `~/.netrc`, убедитесь, что `curl -n` работает.
3. Ответьте письменно: какой из способов выбрали бы для CI-сервера
   и почему?

## Результат

**В отчёт:** изменённую строку из publish.sh, вывод `curl -n`,
ответ на вопрос.

## Моё решение

В `publish.sh` я заменил пароль в коде на чтение переменной окружения.

```bash
PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"
```

```bash
env -u ART_PASSWORD ../pro02-publish/publish.sh 1.2.0
../pro02-publish/publish.sh 1.2.0
```

Без `ART_PASSWORD` скрипт завершился с кодом 1 до отправки запроса. При запуске с переменной из текущей сессии архив `myapp-1.2.0.tar.gz` загрузился с кодом 201.

```text
./pro02-publish/publish.sh: line 6: ART_PASSWORD: Задайте переменную ART_PASSWORD
Код выхода: 1
HTTP 201. Опубликовано: http://localhost:8081/artifactory/myapp-local/myapp/1.2.0/myapp-1.2.0.tar.gz
```

### Проверка .netrc

Для проверки я создал временный домашний каталог. В нём файл `.netrc` доступен только владельцу (`600`). Команда `curl -n` получила список из шести репозиториев без передачи пароля в аргументах.

```bash
(
  set -eu
  HOME=$(mktemp -d)
  export HOME
  trap 'rm -f "$HOME/.netrc" && rmdir "$HOME"' EXIT
  umask 077
  printf 'machine localhost\nlogin admin\npassword %s\n' "$ART_PASSWORD" > "$HOME/.netrc"
  curl -n http://localhost:8081/artifactory/api/repositories
)
```

```json
[ {
  "key" : "example-repo-local",
  "description" : "Example artifactory repository",
  "type" : "LOCAL",
  "url" : "http://localhost:8081/artifactory/example-repo-local",
  "packageType" : "Generic"
}, {
  "key" : "myapp-dev-local",
  "description" : "",
  "type" : "LOCAL",
  "url" : "http://localhost:8081/artifactory/myapp-dev-local",
  "packageType" : "Generic"
}, {
  "key" : "myapp-local",
  "description" : "",
  "type" : "LOCAL",
  "url" : "http://localhost:8081/artifactory/myapp-local",
  "packageType" : "Generic"
}, {
  "key" : "myapp-prod-local",
  "description" : "",
  "type" : "LOCAL",
  "url" : "http://localhost:8081/artifactory/myapp-prod-local",
  "packageType" : "Generic"
}, {
  "key" : "maven-central",
  "description" : "",
  "type" : "REMOTE",
  "url" : "https://repo1.maven.org/maven2/",
  "packageType" : "Maven"
}, {
  "key" : "myapp-all",
  "description" : "",
  "type" : "VIRTUAL",
  "url" : "http://localhost:8081/artifactory/myapp-all",
  "packageType" : "Maven"
} ]
```

### Выбор для CI

Для CI я бы хранил пароль в GitHub Actions Secrets и передавал его через переменную окружения только на шаге публикации. Так можно сменить пароль без правки репозитория и не оставлять файл с учётными данными на машине исполнителя.
