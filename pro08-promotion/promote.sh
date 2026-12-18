#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
file=myapp-1.2.0.tar.gz
base=http://localhost:8081/artifactory
path=myapp/1.2.0/$file
api(){ curl -fsS -u "admin:${ART_PASSWORD:?}" "$@"; }
api -T "../pro02-publish/$file" "$base/myapp-dev-local/$path" >dev.json
api -o promo.tar.gz "$base/myapp-dev-local/$path"
cmp "../pro02-publish/$file" promo.tar.gz
api -T promo.tar.gz "$base/myapp-prod-local/$path" >prod.json
for stage in dev prod; do
  api "$base/api/storage/myapp-$stage-local/$path" | jq -r '.checksums.sha256' >"$stage.sha256"
  echo "$stage $(cat "$stage.sha256")"
done
cmp dev.sha256 prod.sha256
test "$(shasum -a 256 promo.tar.gz | cut -d' ' -f1)" = "$(cat dev.sha256)"
