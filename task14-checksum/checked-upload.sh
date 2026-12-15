#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
file=myapp-1.0.1.tar.gz
path="../task06-build-app/$file"
sum=${1:-$(shasum -a 256 "$path" | cut -d' ' -f1)}
curl -sS -u "admin:${ART_PASSWORD:?}" -H "X-Checksum-Sha256:$sum" \
  -T "$path" -w '\nHTTP %{http_code}\n' \
  "http://localhost:8081/artifactory/myapp-local/myapp/1.0.1-checked/$file"
