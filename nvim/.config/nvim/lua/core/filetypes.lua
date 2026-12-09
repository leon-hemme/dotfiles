-- GTK CSS
vim.filetype.add({
    pattern = {
        [".*/gtk%-[34]%.0/.*%.css"] = "gtkcss",
        [".*/waybar/.*%.css"] = "gtkcss",
        [".*/swaync/.*%.css"] = "gtkcss",
    },
})
vim.treesitter.language.register("css", "gtkcss")
vim.api.nvim_create_autocmd("FileType", {
    pattern = "gtkcss",
    callback = function()
        vim.bo.commentstring = "/* %s */"
    end,
})
