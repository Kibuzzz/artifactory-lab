#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
version=${1:-1.0.0}
file=myapp-$version.tar.gz
curl -fsS -u "admin:${ART_PASSWORD:?}" -T "../task06-build-app/$file" \
  "http://localhost:8081/artifactory/myapp-local/myapp/$version/$file"
