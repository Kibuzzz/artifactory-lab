#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
version=${1:?Передайте версию}
echo "1. Публикация"
source_version=$(cat ../pro02-publish/myapp/VERSION)
if [[ $source_version != "$version" ]]; then
  echo "Нет исходников версии $version. В myapp/VERSION указана $source_version" >&2
  exit 1
fi
../pro02-publish/publish.sh "$version"
echo "2. Деплой"
../pro03-deploy/deploy.sh
echo "3. Проверка"
actual=$(cat ../pro03-deploy/deploy/VERSION)
if [[ $actual != "$version" ]]; then
  echo "Ожидалась $version, получена $actual" >&2
  exit 1
fi
echo "OK: в продуктиве версия $actual"
