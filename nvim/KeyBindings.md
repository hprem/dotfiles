# Key Bindings

`<leader>` is `<Space>`. Everything below is either defined in this config
(`keybindings.vim`, `lua/plugins/*.lua`) or is a plugin default that is active with the
current settings. Generated from a live mapping dump, so it reflects what is actually
registered — not what the docs claim.

> **Known clash:** `<leader>ff`, `<leader>fg`, `<leader>fb`, `<leader>fh` are defined by both
> `lua/plugins/fzf.lua` (fzf-lua) and `keybindings.vim` (telescope). VimScript is sourced last,
> so **telescope wins**. The fzf-lua functions are still callable as `:FzfLua files`,
> `:FzfLua live_grep`, `:FzfLua buffers`, `:FzfLua command_history`.

## Leader mappings

| Keys | Mode | Action | Source |
| --- | --- | --- | --- |
| `<Space>ff` | n | Find files | `keybindings.vim` → telescope (`fzf.lua` version is shadowed) |
| `<Space>fg` | n | Live grep | `keybindings.vim` → telescope (shadowed fzf) |
| `<Space>fb` | n | Buffers | `keybindings.vim` → telescope (shadowed fzf) |
| `<Space>fh` | n | Help tags | `keybindings.vim` → telescope (shadowed fzf `command_history`) |
| `<Space>fw` | n | Grep string (word under cursor) | `keybindings.vim` |
| `<Space>f/` | n | Fuzzy find in current buffer | `keybindings.vim` |
| `<Space>fc` | n | Commands | `keybindings.vim` |
| `<Space>fo` | n | Old files | `keybindings.vim` |
| `<Space>fd` | n | Diagnostics | `keybindings.vim` |
| `<Space>f` | n | Format buffer (only where `ty` is attached) | `lua/plugins/lsp.lua` |
| `<Space>t` | n,o,s,x,v | Move current window to a new tab (`:tab split`) | `keybindings.vim` |
| `<Space>Tab` | n,o,s,x,v | Close current tab (`:tabclose`) | `keybindings.vim` |
| `<Space>S-Tab` | n,o,s,x,v | Close all other tabs (`:tabonly`) | `keybindings.vim` |
| `<Space>s` | n | Horizontal split | `keybindings.vim` |
| `<Space>v` | n | Vertical split | `keybindings.vim` |
| `<Space>w` | n | Write | `keybindings.vim` |
| `<Space>W` | n | Force write | `keybindings.vim` |
| `<Space>q` | n | Close window | `keybindings.vim` |
| `<Space>Q` | n | Quit all | `keybindings.vim` |
| `<Space>tf` | n,t | Toggle **floating** terminal | `lua/plugins/toggleterm.lua` |
| `<Space>tt` | n,t | Toggle terminal in a **new tab** | `lua/plugins/toggleterm.lua` |
| `<Space>th` | n,t | Toggle **horizontal split** terminal | `lua/plugins/toggleterm.lua` |
| `<Space>dg` | n | Generate docstring (google style, LuaSnip) | `lua/plugins/neogen.lua` |
| `<Space>ca` | n | CodeCompanion: open chat | `lua/plugins/ai.lua` |
| `<Space>cf` | n | CodeCompanion: add file to chat | `lua/plugins/ai.lua` |
| `<Space>ce` | v,s,x,o | CodeCompanion: edit selection in chat | `lua/plugins/ai.lua` |
| `<Space>ci` | v,s,x,o | CodeCompanion: inline edit selection | `lua/plugins/ai.lua` |
| `[ <Space>` | n | Add empty line above cursor | plugin-provided callback (not defined by this config; source not located in `start/`) |
| `] <Space>` | n | Add empty line below cursor | same |

## Non-leader bindings from this config

| Keys | Mode | Action |
| --- | --- | --- |
| `<Tab>` / `<S-Tab>` | n,o,s,x,v | Next / previous tab |
| `<M-f>` | n,i,c | Word-forward (`<S-Right>`) |
| `<M-b>` | c | Word-backward (`<S-Left>`) |
| `<M-BS>` | i,c | Delete previous word (`<C-w>`) |

## LSP (attached per-buffer, Python via `ty`)

| Keys | Action |
| --- | --- |
| `K` | Hover documentation |
| `gd` | Go to definition |
| `gr` | Go to references |
| `<C-w>d`, `<C-w><C-D>` | Show diagnostics under cursor |
| `<C-S>` (insert) | Signature help |

## Terminals (toggleterm)

| Keys | Mode | Action |
| --- | --- | --- |
| `<Esc>` / `jk` | t | Leave terminal → normal mode |
| `<C-q>` | t | Close the terminal window/tab |
| `<Space>tf` / `tt` / `th` | t | Toggle the same terminal type again without leaving |

`close_on_exit = true`, so exiting the shell closes the window/tab.

## Completion (blink.cmp v2, `super-tab` preset — Python filetypes only)

| Keys | Action |
| --- | --- |
| `<Tab>` | Accept / jump to next snippet placeholder |
| `<S-Tab>` | Previous snippet placeholder |
| `<Up>` / `<Down>` | Scroll documentation (overrides the preset's select prev/next) |
| `<C-Space>` | Show menu + documentation |
| `<C-e>` | Cancel / hide menu |
| `<C-n>` / `<C-p>` | Select next / previous item |
| `<C-b>` / `<C-f>` | Scroll documentation up / down |
| `<C-k>` | Toggle signature help |
| `<CR>` | Passed through to Neovim (`fallback`) |

## Fuzzy finder / picker internals

- **fzf-lua** (`:FzfLua …`): `<CR>` open, `<C-x>` split, `<C-v>` vertical split,
  `<C-t>` new tab, `<Esc>` close. File finding uses `rg --files --hidden`.
- **telescope** insert-mode extras: `<C-n>`/`<C-p>` history, `<C-j>`/`<C-k>` selection,
  `<C-c>` close.
- **noice** messages (all verified present): `:Noice`, `:NoiceHistory`, `:NoiceLast`,
  `:Noice pick` (telescope/fzf-lua history browser). The cmdline popup is centred in the
  editor; long messages open in a scrollable split.

## Plugin defaults worth remembering

| Keys | Action | Plugin |
| --- | --- | --- |
| `gcc` / `gbc`, `gc` / `gb` (v) | Toggle comment on line / block | `Comment.nvim` |
| `<Space><Space>` then `s` / `f` / `t` / `;` | EasyMotion jump (double-space prefix, since `g:EasyMotion_leader_key` is unset) | `easymotion` (default mappings on) |
| `<C-,>` | Toggle Claude Code | `claude-code.nvim` |
| `<Space>cC` / `<Space>cV` | Claude Code: continue / verbose | `claude-code.nvim` |
| `<C-c>` (chat buffer) | Close the CodeCompanion chat buffer | `codecompanion.nvim` (chat keymaps n/i) |
| `<Tab>` / `<S-Tab>` (snippet) | LuaSnip jump between placeholders | `LuaSnip` |
| Left-click a tab (and the `x` close button in the tabline) | Switch / close tab | `tabby.nvim` |
| `[d`, `]d` | Previous / next diagnostic | Neovim built-in (`gitsigns.nvim` ships no default maps here) |
| `grn`, `gra`, `grr`, `gri`, `grt`, `grx` | Rename, code action, references, implementation, type definition, codelens | Neovim built-in LSP defaults |
| *(none)* | stage/hunk/revert actions | `gitsigns.nvim` is configured as `setup {}`, so it registers no keymaps |

## Neo-tree buffer-local keys

Active when the neo-tree window is focused: `P` preview toggle, `a`/`A` add file/dir,
`d` delete, `r` rename, `y`/`x`/`p` copy/cut/paste, `c`/`m` copy/move, `q` close,
`R` refresh, `i` file details, `s` open vsplit, `<`/`>` switch source, `?` help.

## Adding a binding

Prefer `vim.keymap.set` inside the owning `lua/plugins/<plugin>.lua` with a `desc`, using
`{ buffer = … }` for buffer-local maps. Do not add duplicates to `keybindings.vim` — it is
sourced last and silently overrides the Lua definitions.