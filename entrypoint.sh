#!/usr/bin/env sh
set -eu

MEMORY="${MEMORY:-4G}"
AUTH_AUTO="${AUTH_AUTO:-false}"
LOG_FILE="/opt/hytale/logs/console.log"
CONSOLE_FIFO="/opt/hytale/console.fifo"

mkdir -p "$(dirname "$LOG_FILE")"

if [ -p "$CONSOLE_FIFO" ]; then
  :
else
  rm -f "$CONSOLE_FIFO"
  mkfifo "$CONSOLE_FIFO"
fi

# Keep FIFO open so writers can connect at any time
exec 3<>"$CONSOLE_FIFO"

java -Xmx"${MEMORY}" -Xms"${MEMORY}" -XX:AOTCache=HytaleServer.aot -jar HytaleServer.jar --assets Assets.zip < "$CONSOLE_FIFO" 2>&1 | tee "$LOG_FILE" &
SERVER_PID=$!

if [ "$AUTH_AUTO" = "true" ]; then
  # Wait for server to boot
  while ! grep -q "Hytale Server Booted!" "$LOG_FILE" 2>/dev/null; do
    sleep 1
  done

  sleep 1

  # Check if auth is needed and try to inject it
  if grep -q "No server tokens configured" "$LOG_FILE"; then
    printf "auth login device\r\n" >&3 || true
  fi
fi

wait "$SERVER_PID"
