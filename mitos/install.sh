#!/usr/bin/env bash
#
# Mitos installer: fetches a release binary from upstream and links the binary
# plus this directory's config into place.
#
set -euo pipefail

REPO="mitos-editor/mitos"
PKG_DIR="$HOME/pkgs"
BIN_DIR="$HOME/.local/bin"
CFG_DIR="$HOME/.config/mitos"

die() { echo "ERROR: $*" >&2; exit 1; }
command -v jq >/dev/null 2>&1 || die "jq is required"

# Resolve the platform/arch and pick the matching release asset.
arch=$(uname -m)
case "$arch" in
  arm64|aarch64) arch=aarch64 ;;
  x86_64|amd64)  arch=x86_64 ;;
  *) die "unsupported architecture: $arch" ;;
esac

os=$(uname -s | tr '[:upper:]' '[:lower:]')
[ "$os" = darwin ] || [ "$os" = linux ] || die "unsupported OS: $os"

api="https://api.github.com/repos/${REPO}/releases/latest"
rel=$(curl -sfL "$api") || die "could not fetch release info from $api"
version=$(jq -r '.tag_name // empty' <<<"$rel")
[ -n "$version" ] || die "could not determine latest release version"

url=$(jq -r --arg os "$os" --arg arch "$arch" \
  '.assets[] | select((.name | ascii_downcase) | contains($os)) | select((.name | ascii_downcase) | contains($arch)) | .browser_download_url' <<<"$rel" | head -n1)
[ -n "$url" ] || die "no $os/$arch asset in release $version"
pkg=$(basename "$url")
root=$(printf '%s\n' "$pkg" | sed -E 's/\.(tar\.(xz|gz|bz2)|tgz|zip)$//')

mkdir -p "$PKG_DIR" "$BIN_DIR"
echo "Installing mitos ${version} (${arch}-${os}) from $url"

if [ ! -d "$PKG_DIR/$root" ]; then
  if [ -f "$PKG_DIR/$pkg" ]; then
    echo "Using cached archive $PKG_DIR/$pkg"
  else
    wget -q -P "$PKG_DIR" "$url" || die "download failed: $url"
  fi
  case "$pkg" in
    *.zip) unzip -q "$PKG_DIR/$pkg" -d "$PKG_DIR" ;;
    *) tar -xf "$PKG_DIR/$pkg" -C "$PKG_DIR" ;;
  esac
fi

link="$PKG_DIR/$root"
binary=$(find "$link" -maxdepth 1 -type f -name ms | head -n1)
[ -n "$binary" ] || die "extracted archive has no ms binary"

ln -sfn "$link" "$PKG_DIR/mitos"
ln -sfn "$binary" "$BIN_DIR/ms"

# Config: link this directory so config edits stay tracked in dotfiles.
mkdir -p "$(dirname "$CFG_DIR")"
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
if [ ! -e "$CFG_DIR" ]; then
  ln -s "$here" "$CFG_DIR"
else
  echo "Keeping existing config at $CFG_DIR"
fi

"$BIN_DIR/ms" --version 2>/dev/null || true
echo "Installed: $($BIN_DIR/ms --version)"
