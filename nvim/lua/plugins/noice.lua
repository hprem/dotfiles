-- noice: replaces the UI for messages, cmdline and popupmenu
require("noice").setup({
  presets = {
    bottom_search = true,        -- keep the classic bottom cmdline for / and ?
    long_message_to_split = true, -- long messages go to a scrollable split
  },
  -- The 'command_palette' preset parks the cmdline near the top (row = 3);
  -- instead center the cmdline and its completion popup in the editor.
  views = {
    cmdline_popup = {
      position = { row = "50%", col = "50%" },
    },
    cmdline_popupmenu = {
      relative = "editor",
      position = { row = "50%", col = "50%" },
      size = { width = 60, height = "auto", max_height = 15 },
    },
  },
  lsp = {
    -- render LSP hover/docs with treesitter (markdown parsers required)
    override = {
      ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
      ["vim.lsp.util.stylize_markdown"] = true,
    },
  },
})