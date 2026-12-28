-- providers
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

-- colorscheme
vim.cmd.colorscheme("catppuccin")

-- completions
vim.opt.completeopt = { "menuone", "noinsert", "noselect" }
vim.api.nvim_set_hl(0, "CmpItemKind", { default = true, link = "CmpItemMenuDefault" })
