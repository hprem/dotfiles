# Dotfiles

Personal macOS/Linux workstation setup: shell, editors, multiplexer and a few CLI tools,
kept as plain files in git and linked into place by `install.sh`.

## Layout

```text
dotfiles/
├── install.sh          Top-level entry point: creates symlinks, installs oh-my-zsh,
│                       then offers to run each component's installer
├── zsh/                Symlinked into ~ as dotfiles (zshrc, zsh.alias, zsh.env, p10k.zsh)
├── python/             Symlinked into ~ as dotfiles (pdbrc, pdbrc.py, pystartup.py)
├── nvim/               Self-contained Neovim config (see nvim/README.md)
├── tmux/               tmux.conf; TPM cloned by tmux/install.sh (see tmux/README.md)
├── bat/                bat themes; themes cached via `bat cache --build` (see bat/README.md)
└── mitos/              Mitos config.toml + languages.toml (see mitos/README.md)
```

Two linking conventions, deliberately different:

- **`~/.config/<dir>`** for XDG apps (`nvim`, `tmux`, `mitos`) — the directory itself is
  symlinked, so `~/.config/nvim` *is* `dotfiles/nvim`.
- **`~/.<file>`** for tools that insist on dotfiles in `$HOME` (`zsh`, `python`) — every file
  in the directory is symlinked individually as `~/.<filename>`.

Symlinks are created only if the target does not already exist, so re-running `install.sh`
won't clobber local files.

## Installing

```sh
./install.sh          # symlinks + oh-my-zsh, then prompts for nvim / tmux / mitos
```

Each component also has its own installer, safe to run standalone:

| Component | Command | Notes |
| --- | --- | --- |
| nvim | `nvim/install.sh` | Installs Neovim + tooling per OS, bootstraps plugins via vim.pack; `--no-nvim` skips Neovim itself, `SKIP_DEPS=1` skips tooling |
| tmux | `tmux/install.sh` | Clones TPM, then `<prefix> + I` installs the plugins |
| mitos | `mitos/install.sh` | Fetches a Mitos build into `~/pkgs` and links the binary |
| bat | `bat/install.sh` | Rebuilds the theme cache |
| zsh | — | Files only; oh-my-zsh is handled by the top-level script |

## Conventions

- One directory per tool; config lives beside its own `install.sh`, and anything with real
  detail gets its own `README.md` in that directory (`nvim/`, `tmux/`, `bat/`, `mitos/`).
- Keep installers idempotent and additive — guard with `[ -e ... ] && continue` rather than
  overwriting.
- Prefer zero-extra-dependency configs. Tools that need a plugin manager (tmux/TPM) use the
  smallest thing that works; nvim uses Neovim's built-in `vim.pack` instead of lazy.nvim.
- Note *why* in comments, not *what*: platform quirks, upstream API changes, version floors.

## Related docs

- `nvim/README.md` — Neovim config layout, load order, per-OS install matrix and gotchas
- `nvim/KeyBindings.md` — Neovim mapping reference
- `tmux/README.md`, `bat/README.md`, `mitos/README.md` — per-tool notes