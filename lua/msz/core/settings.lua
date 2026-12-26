-- <leader>
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- line numbers
vim.o.number = true
vim.o.relativenumber = true

-- tabs && indentation
vim.o.tabstop = 2
vim.o.softtabstop = 2
vim.o.shiftwidth = 2
vim.o.expandtab = true
vim.o.autoindent = true
vim.o.breakindent = true

-- search
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.tagcase = "followscs"

-- cursor
vim.o.cursorline = true
vim.o.cursorbind = false
vim.o.guicursor =
  "n-v-c:block,i-ci-ve:ver25,r-cr:hor20,o:hor50,a:blinkwait700-blinkoff400-blinkon250-Cursor/lCursor,sm:block-blinkwait175-blinkoff150-blinkon175"

-- appearance
vim.o.termguicolors = true
vim.o.signcolumn = "yes:2"
vim.o.syntax = "on"
vim.o.ruler = true

-- buffer
vim.o.title = true
vim.o.hidden = true

-- words
vim.opt.iskeyword:append("-")
vim.o.backspace = "indent,eol,start,nostop"
vim.o.clipboard = "unnamedplus"

-- split window
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.splitkeep = "screen"
vim.o.startofline = true

-- navigation
vim.o.scrolloff = 3
vim.o.mouse = "a"

-- file
vim.o.swapfile = false
vim.o.undofile = true
vim.o.encoding = "utf-8"

-- command bar
vim.o.wildmenu = true
vim.o.cmdheight = 0
vim.o.showcmd = false
vim.o.showcmdloc = "statusline"

-- edditing
vim.o.ttimeout = true
vim.o.ttimeoutlen = 50
vim.o.updatetime = 4000
vim.o.confirm = true

-- search
vim.o.showmatch = true
vim.o.incsearch = true

-- fold
vim.o.foldmethod = "expr"
vim.o.foldexpr = "nvim_treesitter#foldexpr()"
vim.o.foldlevel = 4

-- ai
vim.opt.laststatus = 3
