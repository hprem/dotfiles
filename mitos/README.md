# Mitos

[Mitos](https://github.com/mitos-editor/mitos) is a vim-like editor aimed at being more
approachable than Neovim — useful when Neovim's plugin surface feels like too much upkeep.

### Install

`install.sh` resolves the latest release from upstream, picks the asset matching your
architecture and OS, extracts it under `~/pkgs`, and links both the binary and this
directory's config (`~/.config/mitos`).

```sh
./install.sh              # latest release
./install.sh v0.3.0       # pinned version
```

Assets are named `mitos-<version>-<arch>-<os>.tar.xz`, where arch is `aarch64`/`x86_64`
and os is `linux`/`darwin`. Windows assets exist upstream (`*.zip`) but this script does
not handle them.

### Install bash lsp
```sh
# Install shellcheck
mkdir -p ~/.pkgs
wget -qO- "https://github.com/koalaman/shellcheck/releases/download/latest/shellcheck-latest.linux.x86_64.tar.xz" | tar --strip-components 1 --wildcards -C ~/pkgs/ -xJv '**/shellcheck'
ln -s ~/pkgs/shellcheck ~/.local/bin

# Install shfmt - shell formatter
wget https://github.com/mvdan/sh/releases/download/v3.12.0/shfmt_v3.12.0_linux_amd64
chmod +x shfmt_v3.12.0_linux_amd64
ln -s ~/.pkgs/shfmt_v3.12.0_linux_amd64  ~/.local/bin/shfmt

# Bash lsp
# TODO: check if there is a better way to install it without snap
sudo snap install bash-language-server --classic
```

### Install python lsp
```sh
```