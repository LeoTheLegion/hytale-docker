#!/usr/bin/env bash
set -euo pipefail

WORKDIR="$(pwd)"
ARTIFACTS_DIR="$WORKDIR/server-artifacts"
DL_DIR="$WORKDIR/.downloader"

cleanup() {
	rm -rf "$DL_DIR"
}

trap cleanup EXIT

if [[ -d "$ARTIFACTS_DIR" ]]; then
	rm -rf "$ARTIFACTS_DIR"
fi
mkdir -p "$ARTIFACTS_DIR" "$DL_DIR"

echo "Downloading Hytale Downloader CLI..."
if command -v curl >/dev/null 2>&1; then
	curl -sSL https://downloader.hytale.com/hytale-downloader.zip -o "$DL_DIR/hytale-downloader.zip"
else
	echo "Error: curl is required but not found. Install curl and re-run."
	exit 1
fi

unzip -qo "$DL_DIR/hytale-downloader.zip" -d "$DL_DIR"

DOWNLOADER_BIN=""
UNAME_OUT="$(uname -s 2>/dev/null || echo "")"
IS_WINDOWS=false
case "$UNAME_OUT" in
	MINGW*|MSYS*|CYGWIN*) IS_WINDOWS=true ;;
esac

if $IS_WINDOWS; then
	if [[ -f "$DL_DIR/hytale-downloader-windows-amd64.exe" ]]; then
		DOWNLOADER_BIN="$DL_DIR/hytale-downloader-windows-amd64.exe"
	else
		echo "Error: Windows downloader binary not found in the zip."
		exit 1
	fi
else
	if [[ -f "$DL_DIR/hytale-downloader-linux-amd64" ]]; then
		mv "$DL_DIR/hytale-downloader-linux-amd64" "$DL_DIR/hytale-downloader"
		chmod +x "$DL_DIR/hytale-downloader"
		DOWNLOADER_BIN="$DL_DIR/hytale-downloader"
	else
		echo "Error: Linux downloader binary not found in the zip."
		exit 1
	fi
fi

echo "Running Hytale Downloader (OAuth2 login required)..."
"$DOWNLOADER_BIN" -download-path "$DL_DIR/game.zip"

echo "Extracting server artifacts..."
unzip -qo "$DL_DIR/game.zip" -d "$DL_DIR"
cp "$DL_DIR/Server/HytaleServer.jar" "$ARTIFACTS_DIR/"
cp "$DL_DIR/Server/HytaleServer.aot" "$ARTIFACTS_DIR/"
cp "$DL_DIR/Assets.zip" "$ARTIFACTS_DIR/"

echo "Done. Files saved to $ARTIFACTS_DIR"

if [[ -f "$WORKDIR/.hytale-downloader-credentials.json" ]]; then
	rm -f "$WORKDIR/.hytale-downloader-credentials.json"
fi
