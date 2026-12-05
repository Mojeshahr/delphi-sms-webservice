#!/bin/bash
# The other half of the contract: a 200 answer carrying Success=false must stop
# the example. The method name gets a prefix so the stub has no entry for it and
# answers with a failure envelope.
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
export PAYAM_RESAN_TEMPLATE_KEY=verifycode PAYAM_RESAN_GROUP_ID=530000000000000001
export PAYAM_RESAN_CAMPAIGN_ID=520000000000000001
mkdir -p /tmp/build /tmp/fail

fpc -Mdelphi -Fcutf8 -FE/tmp/build -o/tmp/build/stub testing/stub.pas >/dev/null 2>&1
/tmp/build/stub &
STUB=$!
sleep 3
trap 'kill $STUB 2>/dev/null' EXIT

status=0
for f in examples/v4/*.dpr examples/v4-indy/*.dpr examples/v3/*.dpr examples/v3-indy/*.dpr; do
  name=$(basename "$f")
  sed -e 's#https://www.payam-resan.com/api/V3/#http://127.0.0.1:8099/api/V3/Unknown#' \
      -e 's#https://www.payam-resan.com/uapi/v4/#http://127.0.0.1:8099/uapi/v4/Unknown#' "$f" > "/tmp/fail/$name"

  if ! fpc -Mdelphi -Fcutf8 -Futesting/fpc-shims -FU/tmp/build -FE/tmp/build -o"/tmp/build/f-${name%.dpr}" "/tmp/fail/$name" >/dev/null 2>&1; then
    echo "BUILD FAILED  $name"
    status=1
    continue
  fi

  out=$(PAYAM_RESAN_API_KEY=123456-XXXXXXXXXXXXXXX PAYAM_RESAN_SENDER=30004040 \
        "/tmp/build/f-${name%.dpr}" 2>&1)
  code=$?

  # The message text is checked by its error code rather than its Persian, since
  # the console mangles literals in this image while the values do arrive intact.
  if [ "$code" -eq 1 ] && printf '%s' "$out" | grep -q '404'; then
    echo "PASS  $name  exit=$code"
  else
    echo "FAILED  $name  exit=$code"
    printf '%s\n' "$out" | head -3 | sed 's/^/        /'
    status=1
  fi
done
exit $status
