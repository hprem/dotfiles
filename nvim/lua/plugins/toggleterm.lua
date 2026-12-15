-- toggleterm: floating / tab terminals
require("toggleterm").setup({
  size = function(term)
    -- larger floating window than the horizontal/vertical splits
    if term.direction == "float" then return 20 end
    if term.direction == "tab" then return 30 end
    return 15
  end,
  direction = "float",
  float_opts = {
    border = "rounded",
    winblend = 0,
  },
  -- Terminal-mode keymaps (active inside a terminal buffer)
  on_open = function(term)
    vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], { buffer = term.bufnr, desc = "Terminal: normal mode" })
    vim.keymap.set("t", "jk", [[<C-\><C-n>]], { buffer = term.bufnr, desc = "Terminal: normal mode" })
    vim.keymap.set("t", "<C-q>", function() term:close() end,
      { buffer = term.bufnr, desc = "Terminal: close" })
  end,
})

local tt = require("toggleterm.terminal")

-- <leader>tf : toggle a FLOATING terminal
vim.keymap.set({ "n", "t" }, "<leader>tf", function()
  tt.Terminal:new({ direction = "float", close_on_exit = true }):toggle()
end, { desc = "Terminal: floating" })

-- <leader>tt : toggle a terminal in a new TAB
vim.keymap.set({ "n", "t" }, "<leader>tt", function()
  tt.Terminal:new({ direction = "tab", close_on_exit = true }):toggle()
end, { desc = "Terminal: tab" })

-- <leader>th : toggle a horizontal split terminal (handy extra)
vim.keymap.set({ "n", "t" }, "<leader>th", function()
  tt.Terminal:new({ direction = "horizontal", close_on_exit = true }):toggle()
end, { desc = "Terminal: horizontal split" })