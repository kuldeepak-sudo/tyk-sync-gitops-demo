#!/usr/bin/env bash
# Calls the Orders API on a gateway and checks it serves the version in Git.
# usage: smoke-test.sh <gateway-url> <api-key>
set -euo pipefail
gw=$1 key=$2
want=$(jq -r '.oas.info.version' apis/orders-api.json)
for i in $(seq 1 10); do   # gateways pick up Dashboard changes within a few seconds
  hdr=$(curl -s -o /dev/null -D - -H "Authorization: $key" "$gw/orders/v1/orders" | tr -d '\r')
  code=$(echo "$hdr" | awk 'NR==1{print $2}')
  got=$(echo "$hdr" | awk -F': ' 'tolower($1)=="x-orders-api-version"{print $2}')
  echo "try $i: HTTP $code, X-Orders-Api-Version=$got (want $want)"
  [ "$code" = 200 ] && [ "$got" = "$want" ] && { echo "✓ $gw serves Orders API $want"; exit 0; }
  sleep 3
done
echo "::error::$gw is not serving Orders API $want"; exit 1
