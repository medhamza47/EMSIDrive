#!/usr/bin/env bash
# Checks from outside that a deployed environment answers: deploy/smoke-test.sh http://localhost:8180
set -euo pipefail
url=${1:?usage: smoke-test.sh <address>}

check() { # description, expected status, curl arguments
  local got
  got=$(curl -s -o /dev/null -w '%{http_code}' --retry 5 --retry-connrefused --max-time 15 "${@:3}")
  if [ "$got" = "$2" ]; then echo "ok    $1 ($got)"; else echo "FAIL  $1: expected $2, got $got"; exit 1; fi
}
check "admin site"                       200 "$url/"
check "rides refused without an account" 401 "$url/api/v1/marketplace/listings?kind=OFFER"
# An unknown account reaches the database, then is refused.
check "login refused for an unknown account" 401 -X POST -H 'Content-Type: application/json' \
  -d '{"email":"nobody@emsi-edu.ma","password":"wrong-password"}' "$url/api/v1/auth/login"
