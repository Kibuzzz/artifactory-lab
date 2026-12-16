#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
versions=$(../versions.sh)
keep=2
total=$(printf '%s\n' "$versions" | awk 'NF{n++}END{print n+0}')
echo "Найдено версий: $total, оставляем до $keep"
if (( total <= keep )); then exit 0; fi
printf '%s\n' "$versions" | head -n "$((total-keep))" | while read -r v; do
  curl -fsS -u "admin:$ART_PASSWORD" -X DELETE "http://localhost:8081/artifactory/myapp-local/myapp/$v/"
  echo "Удалено: $v"
done
