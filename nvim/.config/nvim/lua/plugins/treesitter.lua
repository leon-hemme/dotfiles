return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    dependencies = {
        "windwp/nvim-ts-autotag",
    },
    config = function()
        local treesitter = require("nvim-treesitter")
        treesitter.setup({ install_dir = vim.fn.stdpath("data") .. "/site" })

        local available = treesitter.get_available()
        local can_build = vim.fn.executable("tree-sitter") == 1

        local function enable(buf, lang)
            local ok, highlights = pcall(vim.treesitter.query.get, lang, "highlights")
            if not vim.api.nvim_buf_is_valid(buf) or not ok or not highlights then
                return
            end
            vim.treesitter.start(buf, lang)
            if vim.treesitter.query.get(lang, "indents") then
                vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
            if lang == "markdown" then
                vim.bo[buf].syntax = "ON"
            end
        end

        if can_build then
            treesitter.install({ "vimdoc", "javascript", "jsdoc", "go", "lua", "bash" })
        end

        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("treesitter", { clear = true }),
            callback = function(args)
                local lang = vim.treesitter.language.get_lang(args.match)
                local missing = vim.list_contains(available, lang)
                    and not vim.list_contains(treesitter.get_installed(), lang)
                if can_build and missing then
                    treesitter.install(lang):await(function()
                        vim.schedule(function()
                            enable(args.buf, lang)
                        end)
                    end)
                else
                    enable(args.buf, lang)
                end
            end,
        })
    end,
}
