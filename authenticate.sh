#!/usr/bin/env bash
set -euo pipefail

if ! docker ps --format "{{.Names}}" | grep -q "^hytale-server$"; then
	echo "Error: hytale-server is not running. Start it with docker-compose up -d"
	exit 1
fi

echo "Sending /auth login device to the server console..."
MSYS2_ARG_CONV_EXCL="*" docker exec -i hytale-server sh -c 'printf "auth login device\r\n" > /opt/hytale/console.fifo'

sleep 1

echo "Tailing logs (last 50 lines):"
docker-compose logs --tail=50
