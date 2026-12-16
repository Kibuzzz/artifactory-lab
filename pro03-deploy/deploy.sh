#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
latest=$(../versions.sh | tail -n 1)
echo "Последняя версия: ${latest:?Нет доступных версий}"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
file="myapp-$latest.tar.gz"
curl -fsS -u "admin:$ART_PASSWORD" -o "$work/$file" \
  "http://localhost:8081/artifactory/myapp-local/myapp/$latest/$file"
mkdir "$work/app"
tar -xzf "$work/$file" -C "$work/app" ./main.py ./VERSION
[[ $(cat "$work/app/VERSION") == "$latest" ]]
mkdir -p deploy
cp "$work/app/"{VERSION,main.py} deploy/
echo "Развёрнута версия: $(cat deploy/VERSION)"
