#!/usr/bin/env bash
#
# Mitos installer: fetches a release binary from upstream and links the binary
# plus this directory's config into place.
#
# Usage: ./install.sh [version]   # e.g. ./install.sh v0.3.0
#
set -euo pipefail

REPO="https://github.com/mitos-editor/mitos"
PKG_DIR="$HOME/pkgs"
BIN_DIR="$HOME/.local/bin"
CFG_DIR="$HOME/.config/mitos"

die() { echo "ERROR: $*" >&2; exit 1; }

# Release asset names are mitos-v<ver>-<arch>-<os>.tar.{xz,zip}; pick ours.
arch=$(uname -m)
case "$arch" in
  arm64|aarch64) arch=aarch64 ;;
  x86_64|amd64)  arch=x86_64 ;;
  *) die "unsupported architecture: $arch" ;;
esac

os=$(uname -s | tr '[:upper:]' '[:lower:]')
[ "$os" = darwin ] || [ "$os" = linux ] || die "unsupported OS: $os"

version=${1:-}
if [ -z "$version" ]; then
  version=$(curl -Ls "$REPO/releases/latest" | sed -n 's|.*/tag/\([^"]*\).*|\1|p' | head -n1)
fi
[ -n "$version" ] || die "could not determine latest release version"

pkg="mitos-${version}-${arch}-${os}.tar.xz"
url="${REPO}/releases/download/${version}/${pkg}"

mkdir -p "$PKG_DIR" "$BIN_DIR"
echo "Installing mitos ${version} (${arch}-${os})"

if [ ! -d "$PKG_DIR/mitos-${version}" ]; then
  wget -q -P "$PKG_DIR" "$url" || die "download failed: $url"
  tar -xf "$PKG_DIR/$pkg" -C "$PKG_DIR"
fi

link="$PKG_DIR/mitos-${version}"
[ -x "$link/mitos" ] || die "extracted archive has no mitos binary"

ln -sfn "$link" "$PKG_DIR/mitos"
ln -sfn "$PKG_DIR/mitos/mitos" "$BIN_DIR/mitos"

# Config: link this directory so config edits stay tracked in dotfiles.
mkdir -p "$(dirname "$CFG_DIR")"
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
if [ ! -e "$CFG_DIR" ]; then
  ln -s "$here" "$CFG_DIR"
else
  echo "Keeping existing config at $CFG_DIR"
fi

"$BIN_DIR/mitos" --version 2>/dev/null || true
echo "Installed: $("$BIN_DIR/mitos" --version 2>/dev/null || echo "mitos ${version}")"