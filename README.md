# Hytale Docker Server

Run a Hytale dedicated server in Docker with automatic console command injection via FIFO.

## Prerequisites

- Docker and Docker Compose installed
- A Hytale game license (required for server authentication)

## Quick Start

### 1) Download Server Artifacts

```bash
./build-server-files.sh
```

This script:
- Downloads the Hytale server via the official Hytale Downloader CLI
- Authenticates using OAuth2 device flow
- Extracts `HytaleServer.jar`, `HytaleServer.aot`, and `Assets.zip` into `server-artifacts/`

You'll be prompted to visit a verification URL and enter a code. This generates a credentials file used by the server.

### 2) Build and Start

```bash
docker-compose up --build
```

The container will:
- Start the Java server (boots in ~10–12 seconds)
- Auto-detect if authentication is needed
- Inject `/auth login device` command if required
- Display the device authorization prompt in the logs

### 3) Authorize Server (if needed)

Check the logs for the authorization URL:

```bash
docker-compose logs hytale-server | grep -A 5 "DEVICE AUTHORIZATION"
```

Visit the URL and enter the code shown. Once authorized, the server is ready to accept player connections.

## Console Command Injection

Send commands to the running server via the FIFO:

```bash
docker exec -i hytale-server sh -c 'printf "/your-command\r\n" > /opt/hytale/console.fifo'
```

Or use the provided helper:

```bash
./authenticate.sh
```

This re-runs `/auth login device` if you need to re-authenticate.

## Ports

- **UDP 5520** (QUIC protocol) — Required for client connections
  - Forward UDP 5520 if hosting behind a router (TCP is NOT needed)

## Persistent Data (Bind Mounts)

- `universe/` — World and player save data
- `.cache/` — Optimized file cache
- `logs/` — Server logs

## Configuration

Edit `docker-compose.yml`:

- `MEMORY` — Java heap size (default: 4G)
- `AUTH_AUTO` — Auto-inject `/auth login device` on first boot (default: true)

## Notes

- **Credentials:** Stored in memory during server runtime. On restart, the server will re-authenticate if needed.
- **Console:** Use the FIFO for command injection; stdin doesn't work with Docker's stdout multiplexing.
- **Entrypoint:** `entrypoint.sh` manages the FIFO and optional auto-authentication.

## Official Resources

- [Hytale Server Manual](https://support.hytale.com/hc/en-us/articles/45326769420827-Hytale-Server-Manual)
- [Server Provider Authentication Guide](https://support.hytale.com/hc/en-us/articles/45328341414043-Server-Provider-Authentication-Guide)
