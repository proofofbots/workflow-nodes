#!/usr/bin/env bash
set -euo pipefail

dest="${1:?usage: fetch-bundle.sh <destination dir>}"
url="${CLEARANCE_BUNDLE_URL:-https://raw.githubusercontent.com/proofofbots/assets/main/clearance-node/bundle.tar.xz.gpg}"

if [ -z "${CLEARANCE_BUNDLE_KEY:-}" ]; then
  echo "error: CLEARANCE_BUNDLE_KEY is empty; add it as a repository secret" >&2
  exit 2
fi

mkdir -p "$dest"
curl -fsSL --retry 3 -o "$dest/bundle.tar.xz.gpg" "$url"
printf '%s' "$CLEARANCE_BUNDLE_KEY" | gpg --batch --quiet --pinentry-mode loopback --passphrase-fd 0 \
  --decrypt -o "$dest/bundle.tar.xz" "$dest/bundle.tar.xz.gpg"
tar -xJf "$dest/bundle.tar.xz" -C "$dest"
rm -f "$dest/bundle.tar.xz.gpg" "$dest/bundle.tar.xz"
echo "clearance-node bundle $(cat "$dest/clearance-node/BUILD" 2>/dev/null || echo dev) unpacked to $dest/clearance-node"
