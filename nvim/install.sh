#!/usr/bin/env bash
#
# Neovim bootstrap for this config (dotfiles/nvim).
#
# Usage:
#   ./install.sh            # install/upgrade neovim + tooling, then bootstrap plugins
#   ./install.sh --no-nvim  # only tooling + plugins (keep the neovim already on PATH)
#
# This config uses Neovim's built-in package manager (vim.pack) via a small
# bootstrap in lua/bootstrap.lua: on first start it git-clones every plugin listed
# there into <data>/site/pack/plugins/start and restarts Neovim once.
# There is no lazy.nvim / PlugInstall step any more.
#
# Supported platforms:
#   macOS (Homebrew), Debian/Ubuntu (apt), Fedora/RHEL (dnf), Arch (pacman).
#   On Debian/Ubuntu/Fedora the Neovim in the distro repos is usually older than
#   0.12, so this script installs the official release tarball there; on macOS it
#   uses Homebrew, on Arch it uses pacman (which tracks a current Neovim).
#
# Requirements this script enforces:
#   * Neovim >= 0.12   (blink.cmp v2 hard-requires it)
#   * git              (plugin clones)
#   * a C compiler     (tree-sitter parser compilation)
#   * tree-sitter CLI  (nvim-treesitter main branch generates parsers with it)
#   * cargo (optional) (blink.cmp builds its fuzzy matcher from source)
#
# Env knobs:
#   SKIP_DEPS=1   do not touch the system package manager (check and warn only)

set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m warn:\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

os="$(uname -s)"
arch="$(uname -m)"
no_nvim=0
[ "${1:-}" = "--no-nvim" ] && no_nvim=1

# ---------------------------------------------------------------------------
# 1. System dependencies
# ---------------------------------------------------------------------------
detect_pkg_manager() {
  if [ "$os" = "Darwin" ]; then
    command -v brew >/dev/null && { echo brew; return; }
    echo ""
  elif command -v apt-get >/dev/null; then echo apt
  elif command -v pacman >/dev/null; then echo pacman
  elif command -v dnf >/dev/null; then echo dnf
  else echo ""; fi
}

pm="$(detect_pkg_manager)"

sudo_cmd() {
  if [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null; then sudo "$@"; else "$@"; fi
}

install_deps() {
  [ "${SKIP_DEPS:-0}" = "1" ] && { warn "SKIP_DEPS=1 - not installing anything"; return; }
  case "$pm" in
    brew)
      # Homebrew's 'tree-sitter' is the runtime library, NOT the CLI.
      brew install ripgrep || warn "brew install ripgrep failed"
      brew install rustup-init || warn "brew install rustup-init failed (cargo needed for blink fuzzy lib)"
      command -v rustup >/dev/null || warn "run 'rustup-init -y' for cargo"
      ;;
    apt)
      # Debian/Ubuntu ship an older Neovim, so we do not use apt for nvim itself.
      # Their tree-sitter-cli is older than upstream (Debian 0.22.x, Ubuntu 0.2x) but
      # works for generating parsers; fall back to cargo/npm only if it is missing.
      log "Installing build deps via apt (Debian/Ubuntu)"
      sudo_cmd apt-get update -qq || warn "apt-get update failed"
      sudo_cmd apt-get install -y build-essential git curl ca-certificates ripgrep cargo tree-sitter-cli \
        || sudo_cmd apt-get install -y build-essential git curl ca-certificates ripgrep cargo \
        || warn "apt install partially failed"
      ;;
    pacman)
      log "Installing build deps via pacman (Arch)"
      sudo_cmd pacman -Sy --needed --noconfirm base-devel git curl ripgrep rust tree-sitter-cli \
        || warn "pacman install partially failed"
      ;;
    dnf)
      log "Installing build deps via dnf (Fedora/RHEL)"
      sudo_cmd dnf install -y gcc gcc-c++ make git curl ripgrep cargo \
        || warn "dnf install partially failed"
      ;;
    *)
      warn "no known package manager: install git, a C toolchain, ripgrep, cargo and"
      warn "the tree-sitter CLI manually, then re-run with SKIP_DEPS=1"
      ;;
  esac
}

if [ "${SKIP_DEPS:-0}" != "1" ]; then
  install_deps
fi

command -v git >/dev/null || die "git is required"
command -v cc >/dev/null || command -v gcc >/dev/null || die "a C compiler is required (tree-sitter parsers)"

# ---------------------------------------------------------------------------
# 2. Neovim
# ---------------------------------------------------------------------------
install_neovim() {
  if [ "$os" = "Darwin" ]; then
    command -v brew >/dev/null || die "Homebrew is required on macOS"
    if brew list neovim >/dev/null 2>&1; then
      log "Upgrading neovim via Homebrew"
      brew upgrade neovim || warn "brew upgrade neovim failed; continuing"
    else
      log "Installing neovim via Homebrew"
      brew install neovim
    fi
  elif [ "$pm" = "pacman" ]; then
    # Arch tracks a current Neovim, so the packaged one is fine.
    sudo_cmd pacman -Sy --needed --noconfirm neovim
  else
    # Debian/Ubuntu/Fedora repos are too old for Neovim 0.12: use the tarball.
    command -v wget >/dev/null || command -v curl >/dev/null || die "wget or curl is required"
    local tag asset out
    tag="$(curl -Ls -w '%{url_effective}' https://github.com/neovim/neovim/releases/latest | sed 's|.*/||')"
    case "$arch" in
      x86_64)  asset="nvim-linux-x86_64.tar.gz" ;;
      aarch64) asset="nvim-linux-arm64.tar.gz" ;;
      *) die "unsupported architecture: $arch" ;;
    esac
    log "Installing neovim ${tag} (${asset})"
    mkdir -p "$HOME/.local"
    out="$(mktemp -d)"
    wget -qO "${out}/${asset}" \
      "https://github.com/neovim/neovim/releases/download/${tag}/${asset}" \
      || curl -fsSL -o "${out}/${asset}" \
         "https://github.com/neovim/neovim/releases/download/${tag}/${asset}"
    tar -xzf "${out}/${asset}" -C "${out}"
    rm -rf "${HOME}/.local/nvim"
    mv "${out}"/nvim-linux-* "${HOME}/.local/nvim"
    mkdir -p "${HOME}/.local/bin"
    ln -sf "${HOME}/.local/nvim/bin/nvim" "${HOME}/.local/bin/nvim"
    rm -rf "$out"
  fi
}

if [ "$no_nvim" -eq 0 ]; then
  install_neovim
fi

command -v nvim >/dev/null || die "neovim not found on PATH (check ~/.local/bin)"

nvim_version="$(nvim --version | head -n1 | sed -E 's/.*NVIM v?([0-9.]+).*/\1/')"
log "Using neovim ${nvim_version}"
case "$nvim_version" in
  0.1[2-9]*|0.[2-9]*|[1-9]*) ;;
  *) warn "neovim ${nvim_version} is too old: blink.cmp v2 requires 0.12+" ;;
esac

# ---------------------------------------------------------------------------
# 3. tree-sitter CLI (needed to generate/compile parsers)
#    NOTE: Homebrew's "tree-sitter" formula is the runtime C library only and
#    does NOT provide the CLI. Prefer tree-sitter-cli / cargo / npm.
# ---------------------------------------------------------------------------
if command -v tree-sitter >/dev/null; then
  log "tree-sitter CLI present: $(tree-sitter --version)"
elif command -v npm >/dev/null; then
  log "Installing tree-sitter-cli via cargo"
  cargo install tree-sitter-cli
elif command -v npm >/dev/null; then
  log "Installing tree-sitter-cli via npm"
  npm install -g tree-sitter-cli
else
  warn "no tree-sitter CLI: install one (cargo install tree-sitter-cli | npm i -g tree-sitter-cli),"
  warn "otherwise :TSInstall and parser generation will fail with ENOENT 'tree-sitter'."
fi

# ---------------------------------------------------------------------------
# 4. Rust toolchain (optional, only if blink.cmp has to build its fuzzy lib)
# ---------------------------------------------------------------------------
if ! command -v cargo >/dev/null; then
  warn "cargo not found: blink.cmp v2 has no prebuilt v2 release assets yet, so the"
  warn "fuzzy matcher normally needs a one-time cargo build. Install rustup if it fails."
fi

# ---------------------------------------------------------------------------
# 5. Bootstrap plugins (the clone loop lives in lua/bootstrap.lua)
# ---------------------------------------------------------------------------
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
if [ ! -e "$config_dir/init.vim" ]; then
  warn "expected config at ${config_dir}/init.vim - symlink this repo there:"
  warn "  ln -sfn $(pwd) ${config_dir}"
fi

if command -v nvim >/dev/null; then
  log "First launch: cloning plugins listed in lua/init.lua (nvim will restart itself)"
  nvim --headless "+sleep 5" +qa >/dev/null 2>&1 || true
  log "Second launch: verifying startup"
  nvim --headless "+sleep 2" +qa >/dev/null 2>&1 || true
fi

echo
plugdir="$(nvim --clean --headless -c 'lua io.write(vim.fn.stdpath("data"))' -c 'qa' 2>/dev/null | tr -d '\n')"
log "Done. Plugins live in ${plugdir:-<nvim data dir>}/site/pack/plugins/start"
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) warn "make sure ~/.local/bin is on your PATH" ;;
esac
echo "Run :checkhealth, and see KeyBindings.md for the mapping reference."