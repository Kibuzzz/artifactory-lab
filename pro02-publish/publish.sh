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
