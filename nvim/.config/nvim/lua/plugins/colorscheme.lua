return {
    "folke/tokyonight.nvim",
    priority = 1000,
    opts = {},
    config = function()
        local palette = require("palette")
        require("tokyonight").setup({
            style = "night",
            transparent = true,
            terminal_colors = true,
            styles = {
                comments = { italic = false },
                keywords = { italic = false },
                sidebars = "dark",
                floats = "dark",
            },
            on_colors = function(c)
                c.comment = palette.muted
                c.dark5 = palette.muted
            end,
            on_highlights = function(hl)
                hl.LineNr = { fg = palette.muted }
                hl.LineNrAbove = { fg = palette.muted }
                hl.LineNrBelow = { fg = palette.muted }
            end,
        })
        vim.cmd("colorscheme tokyonight")
        vim.g.terminal_color_8 = palette.muted
    end,
}
