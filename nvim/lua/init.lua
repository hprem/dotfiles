-- Loaded from init.vim: full config.
-- Minimal variant: init.vim can dofile lua/init.minimal.lua instead.

-- Bootstrap plugins (shared with init.minimal.lua; see lua/bootstrap.lua)
local bootstrap = require('bootstrap')
bootstrap.install(bootstrap.plugins)

-- Catppuccin Theme
require('plugins.catppuccin')

-- Statusline (lualine)
require('plugins.lualine')

-- Tabby
require('plugins.tabby')

-- Neo Tree
require("plugins.neotree")

-- Telescope 
require("plugins.telescope")

-- Fzf
require("plugins.fzf")

-- LSP and Code Completion
require("plugins.treesitter")
require("plugins.lsp")      -- Native LSP setup
require("plugins.luasnip")  -- Snippets (Required by blink)
require("plugins.blink")    -- Completion UI
require("plugins.noice")    -- Messages / cmdline UI
require("plugins.toggleterm") -- Floating / tab terminals
require("plugins.neogen")   -- Docstrings

-- Local LLMs
require('plugins.ai')
require('plugins.claude-code')

-- Minor UX plugins
require('plugins.ibl')
require('plugins.comment')
require('plugins.gitsigns')

-- enable ruff & ty LSP servers for Python
vim.lsp.enable({ 'ruff', 'ty' })

-- autoformat on save
vim.api.nvim_create_autocmd('BufWritePre', {
  pattern = '*.py',
  callback = function(ev)
    vim.lsp.buf.code_action({
      context = { only = { 'source.organizeImports' } },
      apply = true,
    })
    vim.lsp.buf.format({ bufnr = ev.buf, name = 'ruff' })
  end,
})

-- Optional: show diagnostics in a floating window on cursor hold
vim.diagnostic.config({
  virtual_text = true,       -- inline error/warning text
  signs = {
    active = true,
    text = {
      [vim.diagnostic.severity.ERROR] = "",
      [vim.diagnostic.severity.WARN]  = "",
      [vim.diagnostic.severity.HINT]  = "󰟃",
      [vim.diagnostic.severity.INFO]  = "",
    },
  },
  underline = true,          -- underline problematic code
  update_in_insert = false,
  severity_sort = true,
  float = {
    border = 'rounded',
    source = true,           -- show which LSP reported it
  },
})

-- Optional: open float on cursor hover
vim.api.nvim_create_autocmd('CursorHold', {
  callback = function()
    vim.diagnostic.open_float(nil, { focus = false })
  end,
})

-- Use tmux clipboard when running inside tmux
if vim.env.TMUX then
  vim.g.clipboard = {
    name = 'tmux',
    copy = {
      ['+'] = { 'tmux', 'load-buffer', '-' },
      ['*'] = { 'tmux', 'load-buffer', '-' },
    },
    paste = {
      ['+'] = { 'tmux', 'save-buffer', '-' },
      ['*'] = { 'tmux', 'save-buffer', '-' },
    },
    cache_enabled = true,
  }
end

-- Disable modifyOtherKeys mode in tmux to fix paste encoding.
-- tmux intercepts the terminal response so Neovim never confirms the mode,
-- but Ghostty still encodes \n as \e[27;5;106~ during paste.
if vim.env.TMUX then
  vim.api.nvim_create_autocmd('VimEnter', {
    callback = function()
      io.write('\27[>4;0m')
      io.flush()
    end,
  })
end
