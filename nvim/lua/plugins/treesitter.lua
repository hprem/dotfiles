-- nvim-treesitter (main branch / rewrite)
-- NOTE: the master-branch options (ensure_installed, auto_install, highlight, ...)
-- do not exist here. Highlighting is automatic: a parser + queries are enough,
-- and plugin/filetypes.lua wires filetype -> parser.
require("nvim-treesitter.config").setup({})

-- Parsers are installed explicitly: :TSInstall <lang>...
-- Requires the tree-sitter CLI (`npm i -g tree-sitter-cli`) for grammar generation.
local parsers = { "bash", "lua", "markdown", "markdown_inline", "python", "regex", "vim" }

-- Install any wanted parser that is missing, once per session.
-- Silent no-op if the tree-sitter CLI is unavailable.
vim.api.nvim_create_autocmd("User", {
  pattern = "VeryLazy",
  callback = function()
    local installed = require("nvim-treesitter.config").get_installed("parsers")
    local missing = vim.iter(parsers):filter(function(p)
      return not vim.tbl_contains(installed, p)
    end):totable()
    if #missing == 0 then return end
    if vim.fn.executable("tree-sitter") == 0 then
      vim.notify("[treesitter] tree-sitter CLI not found (npm i -g tree-sitter-cli)", vim.log.levels.WARN)
      return
    end
    vim.notify("[treesitter] installing parsers: " .. table.concat(missing, " "), vim.log.levels.INFO)
    require("nvim-treesitter.install").install(missing, { summary = true })
  end,
})