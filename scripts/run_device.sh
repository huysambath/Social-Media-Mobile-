#!/bin/bash
# Runs the app on a real phone, pointed at this Mac's current Wi-Fi address.
#
# The address is looked up every time, so moving to another Wi-Fi network only
# means running this again. Nothing in the source has to change.
#
#   ./scripts/run_device.sh                 # first attached device
#   ./scripts/run_device.sh -d <device-id>  # a particular one
#
# The phone and the Mac have to be on the same Wi-Fi. On mobile data there is
# no route to a private address at all, and no script can change that.

set -euo pipefail

PORT="${API_PORT:-8080}"

# en0 is Wi-Fi on a laptop; en1 covers the odd machine where it is not.
IP="$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null || true)"

if [ -z "$IP" ]; then
  echo "No Wi-Fi address found. Is this Mac connected to Wi-Fi?" >&2
  exit 1
fi

BASE_URL="http://$IP:$PORT/api/v1/mobile"

# A backend bound only to 127.0.0.1 answers the Mac but never the phone, so
# check the address the phone will actually use.
if ! curl -s -o /dev/null --max-time 5 "http://$IP:$PORT/"; then
  echo "Warning: nothing answered on http://$IP:$PORT/" >&2
  echo "Start the backend, and make sure it listens on 0.0.0.0 and not just 127.0.0.1." >&2
fi

echo "API base URL: $BASE_URL"

exec flutter run --dart-define=API_BASE_URL="$BASE_URL" "$@"
