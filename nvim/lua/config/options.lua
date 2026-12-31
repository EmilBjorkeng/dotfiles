vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

local opt = vim.opt

-- UI
opt.number = true
opt.relativenumber = true
opt.termguicolors = true
opt.wrap = false
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.pumheight = 10
opt.splitright = true
opt.splitbelow = true
opt.statusline = "%m%r %f %y %=Ln %l, Col %v   %P "
opt.list = true
opt.listchars = { tab = "> ", trail = "-", nbsp = "+" }
vim.opt.cursorline = true

-- Indentation
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = -1
opt.expandtab = true

-- Search
opt.ignorecase = true
opt.smartcase = true

-- Files and editing
opt.undofile = true
opt.confirm = true
opt.updatetime = 300
opt.spelllang = "en_gb"
