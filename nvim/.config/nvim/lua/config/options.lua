local opt = vim.opt

vim.g.mapleader = " "
vim.g.maplocalleader = ","

opt.number         = true
opt.relativenumber = true
opt.mouse          = "a"
opt.clipboard      = "unnamedplus"
opt.undofile       = true
opt.swapfile       = false
opt.backup         = false
opt.writebackup    = false
opt.termguicolors  = true
opt.signcolumn     = "yes"
opt.scrolloff      = 8
opt.sidescrolloff  = 8
opt.updatetime     = 250
opt.timeoutlen     = 400
opt.splitright     = true
opt.splitbelow     = true
opt.cursorline     = true
opt.wrap           = false
opt.linebreak      = true
opt.showmode       = false
opt.laststatus     = 3

-- indent
opt.expandtab    = true
opt.tabstop      = 4
opt.shiftwidth   = 4
opt.softtabstop  = 4
opt.smartindent  = true

-- search
opt.ignorecase = true
opt.smartcase  = true
opt.incsearch  = true
opt.hlsearch   = true
opt.inccommand = "split"

-- completion
opt.completeopt = { "menu", "menuone", "noselect" }
opt.pumheight   = 12

opt.shortmess:append("cI")
opt.fillchars = { eob = " ", fold = " ", foldopen = "", foldsep = " ", foldclose = "" }

-- globals consumed elsewhere
vim.g.have_nerd_font = true
