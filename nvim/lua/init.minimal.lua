-- Minimal config: same bootstrap machinery as init.lua, fewer plugins.
-- Start it with: nvim --cmd "let g:init_minimal = 1"  (or point init.vim at this file)
-- Useful for bisecting startup problems: no LSP, completion, noice or terminals.

local bootstrap = require('bootstrap')

-- Subset of bootstrap.plugins, by repo name. Everything listed here also exists in
-- lua/init.lua's plugin list, so nothing can drift between the two profiles.
local minimal_names = {
  'catppuccin',        -- colorscheme
  'tabby.nvim',        -- tabline
  'lualine.nvim',      -- statusline
  'neo-tree.nvim',     -- file explorer
  'plenary.nvim',      -- neo-tree dependency
  'nui.nvim',          -- noice dependency
  'nvim-web-devicons', -- icons
}

local selected = {}
for _, plugin in ipairs(bootstrap.plugins) do
  local name = plugin.name or plugin[1]:match('[^/]+$')
  for _, want in ipairs(minimal_names) do
    if name == want then
      selected[#selected + 1] = plugin
    end
  end
end
bootstrap.install(selected)

require('plugins.catppuccin')
require('plugins.lualine')
require('plugins.tabby')
require('plugins.neotree')

require('Comment').setup()