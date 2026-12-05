#!/bin/bash
# Check that malformed envelopes stop cleanly, and V4 row errors are not ignored.
set -eu
export LANG=C.UTF-8 LC_ALL=C.UTF-8
export PAYAM_RESAN_API_KEY=123456-XXXXXXXXXXXXXXX PAYAM_RESAN_SENDER=30004040
export PAYAM_RESAN_TEMPLATE_KEY=verifycode PAYAM_RESAN_GROUP_ID=530000000000000001
export PAYAM_RESAN_CAMPAIGN_ID=520000000000000001
mkdir -p /tmp/build /tmp/response-src
fpc -Mdelphi -Fcutf8 -FE/tmp/build -o/tmp/build/stub testing/stub.pas >/dev/null

for file in examples/v4/*.dpr examples/v4-indy/*.dpr examples/v3/*.dpr examples/v3-indy/*.dpr; do
  name="$(basename "$(dirname "$file")")-$(basename "$file" .dpr)"
  sed 's#https://www.payam-resan.com#http://127.0.0.1:8099#' "$file" > "/tmp/response-src/$name.dpr"
  fpc -Mdelphi -Fcutf8 -Futesting/fpc-shims -FU/tmp/build -FE/tmp/build \
    -o"/tmp/build/$name" "/tmp/response-src/$name.dpr" >/dev/null
done

status=0
for mode in invalid-json missing-envelope invalid-success invalid-result row-errors; do
  STUB_RESPONSE="$mode" /tmp/build/stub &
  stub=$!
  trap 'kill "$stub" 2>/dev/null || true' EXIT
  sleep 1
  count=0
  for file in examples/v4/*.dpr examples/v4-indy/*.dpr examples/v3/*.dpr examples/v3-indy/*.dpr; do
    name="$(basename "$(dirname "$file")")-$(basename "$file" .dpr)"
    if [[ "$mode" == invalid-result && "$file" == examples/v3* ]]; then continue; fi
    if [[ "$mode" == row-errors && "$file" != examples/v4*/phonebook-contacts.dpr && "$file" != examples/v4*/phonebook-group-with-contacts.dpr ]]; then continue; fi
    code=0
    "/tmp/build/$name" >/tmp/response-output.log 2>&1 || code=$?
    if [[ "$code" != 1 ]]; then
      echo "FAIL $mode $file exit=$code"
      cat /tmp/response-output.log
      status=1
    fi
    count=$((count + 1))
  done
  kill "$stub"
  wait "$stub" 2>/dev/null || true
  trap - EXIT
  echo "Checked $mode: $count examples"
done
exit "$status"
