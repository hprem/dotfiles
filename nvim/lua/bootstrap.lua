-- Bootstrap for Neovim's built-in package manager (vim.pack) via plain git clones.
-- Shared by init.lua (full config) and init.minimal.lua (debug subset) so the plugin
-- list and the clone loop exist exactly once.
local M = {}

M.pack_path = vim.fn.stdpath('data') .. '/site/pack/plugins/start'

-- Every plugin this config can use. A profile installs any subset of these by name.
M.plugins = {
  -- Colors/Themes
  { 'catppuccin/nvim', name = 'catppuccin' }, -- colorscheme
  { 'nanozuki/tabby.nvim' },                  -- top nav-bar for tabs & windows
  { 'nvim-lualine/lualine.nvim' },            -- bottom status bar

  -- File explorer & Navigation
  { 'nvim-telescope/telescope.nvim' },
  { 'nvim-neo-tree/neo-tree.nvim' },
  { 'ibhagwan/fzf-lua' },
  -- dependencies
  { 'nvim-lua/plenary.nvim' },
  { 'MunifTanjim/nui.nvim' },
  { 'nvim-tree/nvim-web-devicons' },

  -- Git
  { 'tpope/vim-fugitive' },
  { 'lewis6991/gitsigns.nvim' },
  { 'f-person/git-blame.nvim' },

  -- Indent line
  { 'lukas-reineke/indent-blankline.nvim' },

  -- Movement
  { 'easymotion/vim-easymotion' },

  -- Comment
  { 'numToStr/Comment.nvim' },

  -- Terminals
  { 'akinsho/toggleterm.nvim' },

  -- UI: messages / cmdline / popupmenu
  { 'folke/noice.nvim' },
  { 'rcarriga/nvim-notify' }, -- notification view for noice

  -- Yang syntax highlight
  { 'nathanalderson/yang.vim' },

  -- Code completion
  { 'saghen/blink.cmp' },
  { 'saghen/blink.lib' },                 -- required v2 dependency for blink
  { 'rafamadriz/friendly-snippets' },     -- dependency for blink
  { 'L3MON4D3/LuaSnip' },
  { 'danymat/neogen' },
  { 'nvim-treesitter/nvim-treesitter' },

  -- AI
  { 'greggh/claude-code.nvim' },
  { 'olimorris/codecompanion.nvim' },
}

-- Clone any missing plugin, then restart once when every clone has finished.
function M.install(list)
  local pending = 0
  for _, plugin in ipairs(list) do
    local name = plugin.name or plugin[1]:match('[^/]+$')
    local target = M.pack_path .. '/' .. name
    if vim.fn.empty(vim.fn.glob(target)) > 0 then
      pending = pending + 1
      vim.notify('[vim.pack] Installing ' .. name .. '...')
      vim.fn.jobstart({ 'git', 'clone', 'https://github.com/' .. plugin[1], target }, {
        on_exit = vim.schedule_wrap(function(_, exit_code)
          if exit_code == 0 then
            vim.notify('[vim.pack] ' .. name .. ' installed')
          else
            vim.notify('[vim.pack] Failed to install ' .. name, vim.log.levels.ERROR)
          end
          pending = pending - 1
          if pending == 0 then
            vim.notify('[vim.pack] All plugins installed - restarting')
            vim.defer_fn(function() vim.cmd('restart') end, 500)
          end
        end),
      })
    end
  end
end

return M