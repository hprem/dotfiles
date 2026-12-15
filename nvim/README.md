# Neovim Configuration

A minimal-dependency Neovim setup built around **Neovim's built-in package manager**
(`vim.pack`) — no lazy.nvim, no packer, no `PlugInstall`. Plugins are plain git clones
into `start/`, so everything is eager-loaded and startup stays predictable.

- **Requires:** Neovim **0.12+** (blink.cmp v2 refuses to load on older versions), `git`,
  a C compiler, and the **tree-sitter CLI** for parser generation.
- **Optional:** `cargo` (blink.cmp builds its Rust fuzzy matcher from source once), `ripgrep`
  (used by fzf-lua and telescope for file/grep search).
- **Supported:** macOS (Homebrew), Debian/Ubuntu (apt), Fedora/RHEL (dnf), Arch (pacman).

## Platform notes

The same config works everywhere; only the installation route differs.

| Platform | Neovim source | Build deps | tree-sitter CLI |
| --- | --- | --- | --- |
| **macOS** | `brew install neovim` | `brew install ripgrep rustup-init && rustup-init -y` | `cargo install tree-sitter-cli` (**not** `brew install tree-sitter` — that formula is the runtime library only) |
| **Debian / Ubuntu** | release tarball → `~/.local/nvim` (apt's Neovim is usually older than 0.12) | `sudo apt install build-essential git curl ripgrep cargo` | `sudo apt install tree-sitter-cli` (packaged, but older than upstream), else `npm i -g tree-sitter-cli` / `cargo install tree-sitter-cli` |
| **Fedora / RHEL** | release tarball → `~/.local/nvim` | `sudo dnf install gcc gcc-c++ make git curl ripgrep cargo` | `npm i -g tree-sitter-cli` or `cargo install tree-sitter-cli` (no distro package) |
| **Arch** | `sudo pacman -S neovim` (tracks a current release) | `sudo pacman -S --needed base-devel git curl ripgrep rust tree-sitter-cli` | `pacman -S tree-sitter-cli` |

Then link the config on every platform:

```sh
ln -sfn "$(pwd)" ~/.config/nvim
```

And make sure `~/.local/bin` is on `PATH` on Debian/Ubuntu/Fedora/Linux-arm installs.

### Per-platform gotchas

- **macOS:** never use `brew install tree-sitter` expecting a CLI — it installs the shared
  library, and Neovim then fails with `ENOENT: 'tree-sitter'`. `neovim@0.11` from brew is too
  old for blink.cmp v2.
- **Debian/Ubuntu:** apt's `neovim` is typically 0.9/0.10 — blink.cmp v2 will hard-error. The
  script therefore prefers the upstream tarball into `~/.local/nvim` and symlinks
  `~/.local/bin/nvim`. Snap's Neovim also breaks the config's clipboard/tmux handling.
  `apt install tree-sitter-cli` works but pins an older CLI (0.2x); if generated parsers fail,
  install the current one with `npm i -g tree-sitter-cli` or `cargo install tree-sitter-cli`.
- **Arch:** pacman packages are current enough, and `extra/tree-sitter-cli` provides the CLI,
  so `:TSInstall` works out of the box.
- **All Linux:** parsers are compiled with the system `cc`; a missing toolchain shows up as a
  tree-sitter parse error on buffer open, not at startup.

## Quick start

```sh
./install.sh              # install/upgrade nvim + tooling, then clone plugins
./install.sh --no-nvim    # skip the nvim install, just tooling + plugins
SKIP_DEPS=1 ./install.sh  # do not touch the system package manager
ln -sfn "$(pwd)" ~/.config/nvim   # if the config is not already linked there
```

`install.sh` detects Homebrew / apt / pacman / dnf, installs the build dependencies for that
platform, installs Neovim (Homebrew or pacman on Arch, upstream tarball elsewhere), obtains the
tree-sitter CLI, and boots Neovim twice so the plugin clone loop in `lua/init.lua` runs.
Run it again after pulling changes — it is idempotent.

On first launch Neovim clones every plugin and restarts itself once. Run `:checkhealth`
afterwards. See [KeyBindings.md](KeyBindings.md) for the full mapping reference and
[AGENTS.md](AGENTS.md) for the conventions agents should follow in this repo.

## Layout

```
init.vim            Entry point: sets <leader>, dofile's lua/init.lua, sources the .vim files
lua/init.lua        Full config: requires each lua/plugins/*.lua, then core settings/wiring
lua/bootstrap.lua   Shared vim.pack clone loop + the canonical plugin list
lua/init.minimal.lua  Debug profile: same bootstrap, subset of plugins (no LSP/completion/noice)
lsp/ruff.lua        LSP config for ruff
lsp/ty.lua          LSP config for ty (Astral's Python type checker)
settings.vim        Plain-vim options (tabs, search, cursorline, clipboard, …)
keybindings.vim     Plain-vim hotkeys (tabs, telescope, splits, word motion)
install.sh          Bootstrap script
```

### Load order (matters)

1. `init.vim` sets `mapleader = "<Space>"` **before** any Lua, since Lua keymaps rely on it.
2. `lua/init.lua` clones missing plugins (async, then `:restart`) via `lua/bootstrap.lua`,
   then `require`s each `lua/plugins/*.lua` in dependency order: theme → statusline/tabline →
   explorers → pickers → treesitter → LSP → snippets → completion → UI chrome → terminals →
   docstrings → AI.

`lua/bootstrap.lua` owns the plugin list and the clone loop, and `lua/init.minimal.lua` selects
a named subset of that same list — so the two profiles cannot drift. Run the minimal profile to
bisect startup problems (no LSP, completion, noice or terminals):

```sh
nvim -u /path/to/nvim/lua/init.minimal.lua
```
3. Finally `init.vim` sources `settings.vim` and `keybindings.vim`.

Because step 3 runs **last**, the VimScript hotkeys override the Lua ones on a clash.
Concretely: `<leader>ff`, `<leader>fg`, `<leader>fb`, `<leader>fh` are defined twice —
once by `lua/plugins/fzf.lua` (fzf-lua) and again by `keybindings.vim` (telescope) — and
**telescope wins**. Pick one owner per prefix if you want fzf-lua to be the picker.

### Plugins

| Area | Plugins | Notes |
| --- | --- | --- |
| Theme | `catppuccin/nvim` | `catppuccin-macchiato`, transparent background, integrations for noice/notify/blink_cmp |
| Chrome | `folke/noice.nvim`, `rcarriga/nvim-notify`, `nanozuki/tabby.nvim`, `nvim-lualine/lualine.nvim` | noice replaces messages/cmdline/popupmenu UI; nvim-notify is its notify backend |
| Files | `nvim-telescope/telescope.nvim`, `ibhagwan/fzf-lua`, `nvim-neo-tree/neo-tree.nvim` | both pickers are configured; see the clash note above |
| Git | `tpope/vim-fugitive`, `lewis6991/gitsigns.nvim`, `f-person/git-blame.nvim` | |
| Editing | `numToStr/Comment.nvim`, `easymotion/vim-easymotion`, `lukas-reineke/indent-blankline.nvim`, `akinsho/toggleterm.nvim` | |
| Code | `nvim-treesitter/nvim-treesitter` (**main** branch), `saghen/blink.cmp` + `saghen/blink.lib` (v2), `L3MON4D3/LuaSnip`, `rafamadriz/friendly-snippets`, `danymat/neogen` | |
| Deps | `nvim-lua/plenary.nvim`, `MunifTanjim/nui.nvim`, `nvim-tree/nvim-web-devicons` | |
| AI | `olimorris/codecompanion.nvim`, `greggh/claude-code.nvim` | codecompanion points at a local OpenAI-compatible endpoint in `lua/plugins/ai.lua` |

### Notable behaviours to know

- **blink.cmp is Python-only.** `enabled` returns true for `filetype == "python"` or `""`,
  so completion is off in other filetypes. `fuzzy.implementation = "rust"`, and the native
  library is fetched/built automatically on first start (see below).
- **blink.cmp v2 native lib.** Resolution uses `cmp.library_available()`, i.e. it checks that
  the library actually *loads* on this platform — a stale or wrong-platform `.so` counts as
  missing. The configured order is `download()` then `build()`; downloads need a git tag with
  release assets, and v2 has none yet, so in practice it compiles with cargo into
  `<plugin>/lib/libblink_cmp_fuzzy.dylib.<commit>`. Because the name embeds the commit,
  updating blink.cmp triggers a rebuild.
- **nvim-treesitter is on the `main` (rewrite) branch.** `ensure_installed`, `auto_install` and
  `highlight` do not exist there; highlighting is automatic once parser + queries exist.
  `lua/plugins/treesitter.lua` therefore lists wanted parsers and installs any missing ones on
  `VeryLazy` (guarded on the `tree-sitter` CLI being on PATH). Install manually with
  `:TSInstall <lang>…`.
- **LSP is native.** `vim.lsp.enable({ 'ruff', 'ty' })`; `BufWritePre` on `*.py` runs
  organize-imports then formats with ruff. `LspAttach` keymaps (`K`, `gd`, `gr`, `<leader>f`)
  are attached only for the `ty` client — see `lua/plugins/lsp.lua`.
- **Diagnostics float on `CursorHold`** (`vim.diagnostic.open_float`, unfocused). Handy, but
  noisy if you keep `<C-s>`/`<C-e>` style holds; it is defined in `lua/init.lua`.
- **tmux tweaks.** Inside tmux the config switches to the tmux clipboard and writes
  `\27[>4;0m` on `VimEnter` to disable `modifyOtherKeys` (fixes paste encoding under Ghostty).

## Maintenance

```text
nvim --headless "+sleep 2" +qa        # smoke-test startup
:checkhealth                          # plugin/LSP/tree-sitter health
:TSUpdate                             # refresh parser grammars
nvim --clean                          # start without this config, to isolate problems
```

Plugin updates are plain `git pull` in `~/.local/share/nvim/site/pack/plugins/start/<name>`;
there is no update command, since the bootstrap only clones what is missing.