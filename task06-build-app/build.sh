#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

version=${1:-1.0.0}
case "$version" in
  1.0.0|1.0.1) ;;
  *) echo "Укажите 1.0.0 или 1.0.1" >&2; exit 2 ;;
esac
src="$version/myapp"
[[ $(cat "$src/VERSION") == "$version" ]]
COPYFILE_DISABLE=1 tar -czf "myapp-$version.tar.gz" -C "$src" .
tar -tzf "myapp-$version.tar.gz"
