-- blink for code completion (v2: requires neovim 0.12+ and saghen/blink.lib)
-- The fuzzy matcher is prepared automatically at startup and cached in
-- <plugin>/lib/libblink_cmp_fuzzy.<commit>. Prebuilt downloads are tried first,
-- but they need a git tag that has release assets (none exist for v2 yet),
-- so in practice this builds with cargo. Install rustup for a working setup.
local cmp_ok, cmp = pcall(require, "blink.cmp")
if not cmp_ok then
  vim.notify("[blink] blink.cmp not found", vim.log.levels.ERROR)
  return
end

-- Prepare the fuzzy library. "Available" means it resolves/loads on THIS platform,
-- not merely that some file exists (a stale or wrong-platform .so counts as missing).
if not cmp.library_available() then
  vim.notify("[blink] fetching prebuilt fuzzy matcher...")
  local dl_ok, dl_err = pcall(function()
    cmp.download({ tags = "*", force = true }):pwait()
  end)
  if not dl_ok then
    -- No prebuilt asset for this platform/arch: fall back to compiling from source.
    vim.notify("[blink] prebuilt download failed (" .. tostring(dl_err) .. "), falling back to cargo build")
    local build_ok, build_err = pcall(function() cmp.build():pwait() end)
    if not build_ok then
      vim.notify("[blink] build failed: " .. tostring(build_err) .. " (install rustup, then restart nvim)",
        vim.log.levels.WARN)
    end
  end
end

-- Optional: force-refresh the prebuilt library, e.g. after updating blink.cmp:
--   require('blink.cmp').download({ force = true, tags = '*' }):pwait()

cmp.setup({
  -- CONSTRAINT 1: Enable ONLY for Python
  enabled = function()
    local ft = vim.bo.filetype
    return ft == "python" or ft == ""
  end,

  -- CONSTRAINT 2 & 3: Tab key mapping
  keymap = {
    -- v2 presets (buffer-local in all modes); 'super-tab' matches the old <Tab>-accept setup
    preset = "super-tab",
    -- keep Up/Down for documentation scrolling instead of item selection
    ["<Up>"] = { "show_documentation", "scroll_documentation_up", "fallback" },
    ["<Down>"] = { "scroll_documentation_down", "fallback" },
    ["<CR>"] = { "fallback" },
  },

  -- Use LuaSnip (built-in v2 preset, so expand/active/jump are wired automatically)
  snippets = { preset = "luasnip" },

  sources = {
    default = { "lsp", "snippets", "path", "buffer" },
  },

  -- Performance tweaks
  completion = {
    documentation = { auto_show = false },
    menu = {
      draw = {
        treesitter = { "lsp" },
      },
    },
  },

  fuzzy = { implementation = "rust" },
})
