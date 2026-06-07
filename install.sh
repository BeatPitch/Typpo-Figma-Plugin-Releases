#!/bin/bash
# Typpo Figma Plugin — remote installer.
# Usage: paste this into Terminal:
#   bash <(curl -sL https://raw.githubusercontent.com/BeatPitch/Typpo-Figma-Plugin-Releases/main/install.sh)
set -e

REPO="BeatPitch/Typpo-Figma-Plugin-Releases"
INSTALL_DIR="$HOME/Library/Application Support/Typpo Figma Plugin"
DOCS_URL="https://beatpitch.github.io/Figma-Plugin-Docs/"
TMP_DIR=$(mktemp -d)

cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

echo ""
echo "  ╔══════════════════════════════════════╗"
echo "  ║     Typpo Figma Plugin Installer     ║"
echo "  ╚══════════════════════════════════════╝"
echo ""

# Find the latest release ZIP URL
echo "  → Finding latest release…"
ZIP_URL=$(curl -sL "https://api.github.com/repos/$REPO/releases/latest" \
  | grep '"browser_download_url"' \
  | grep '\.zip"' \
  | head -1 \
  | sed 's/.*"browser_download_url": *"//;s/".*//')

if [ -z "$ZIP_URL" ]; then
  echo "  ✗ Could not find a release. Check your internet connection."
  exit 1
fi

VERSION=$(echo "$ZIP_URL" | grep -o 'v[0-9.]*' | head -1)
echo "  → Downloading ${VERSION:-latest}…"
curl -sL "$ZIP_URL" -o "$TMP_DIR/installer.zip"

echo "  → Extracting…"
unzip -qo "$TMP_DIR/installer.zip" -d "$TMP_DIR"

# Find the payload directory (inside the extracted folder)
PAYLOAD=$(find "$TMP_DIR" -type d -name "payload" | head -1)
if [ -z "$PAYLOAD" ] || [ ! -f "$PAYLOAD/manifest.json" ]; then
  echo "  ✗ Download appears corrupted. Try again."
  exit 1
fi

# Install
echo "  → Installing to $INSTALL_DIR"
mkdir -p "$INSTALL_DIR"
rm -rf "$INSTALL_DIR"/*
cp -R "$PAYLOAD"/* "$INSTALL_DIR"/

# Reveal in Finder
open -R "$INSTALL_DIR/manifest.json"

echo "  → Opening docs…"
open "$DOCS_URL"

# Open the bundled Figma file if present — gives them their own editable copy.
FIG_FILE=$(find "$TMP_DIR" -name "*.fig" | head -1)
if [ -n "$FIG_FILE" ]; then
  echo "  → Opening Figma template file…"
  open "$FIG_FILE"
  # Brief pause so Figma picks up the file before tmp cleanup
  sleep 3
fi

echo ""
echo "  ✓ Typpo Plugin installed!"
echo ""
echo "  Next step (one-time only):"
echo "    1. In Figma → Plugins → Development → Import plugin from manifest…"
echo "    2. Pick the manifest.json that just opened in Finder"
echo ""
echo "  Future updates: just re-run this command."
echo ""
