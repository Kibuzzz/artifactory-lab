#!/usr/bin/env bash
set -euo pipefail
curl -fsS -u "admin:${ART_PASSWORD:?}" http://localhost:8081/artifactory/api/storage/myapp-local/myapp/ |
python3 -c '
import json, re, sys
versions = [c["uri"][1:] for c in json.load(sys.stdin)["children"] if c["folder"]]
for v in sorted((v for v in versions if re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+",v)),
                key=lambda v: tuple(map(int,v.split(".")))):
    print(v)'
