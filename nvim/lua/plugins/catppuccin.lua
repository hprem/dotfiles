require("catppuccin").setup {
    transparent_background = true,
    auto_integrations = true,
    integrations = {
        cmp = true,
        blink_cmp = true,   -- blink.cmp menu/doc styling
        noice = true,       -- NoiceCmdline*, NoiceConfirmBorder, NoiceMini, progress bars
        notify = true,      -- nvim-notify borders/colors used by noice's notify view
        gitsigns = true,
        nvimtree = true,
        mini = {
            enabled = true,
            indentscope_color = "",
        },
    }
}
vim.cmd('colorscheme catppuccin-macchiato')
