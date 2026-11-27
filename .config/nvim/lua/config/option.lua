vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

vim.opt.mouse = ""

vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.synmaxcol = 300
vim.opt.updatetime = 300
vim.opt.redrawtime = 10000
vim.opt.maxmempattern = 20000

vim.o.background = "dark"

--vim.opt.smartindent = true
--vim.opt.autoindent = true
--vim.opt.cindent = true

vim.filetype.add({
  extension = {
    env = "dotenv",
  },
  filename = {
    [".env"] = "dotenv",
    ["env"] = "dotenv",
  },
  pattern = {
    ["[jt]sconfig.*.json"] = "jsonc",
    ["%.env%.[%w_.-]+"] = "dotenv",
  },
})

vim.opt.signcolumn = "yes"
vim.opt.cursorline = true
-- vim.opt.colorcolumn = "80"

vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.shiftround = true
vim.opt.expandtab = true

vim.opt.scrolloff = 5
vim.opt.sidescrolloff = 5
vim.opt.hlsearch = true
vim.opt.incsearch = true
-- vim.opt.wrap = false
vim.opt.termguicolors = true
vim.opt.guicursor = "i:block"

vim.g.omni_sql_no_default_maps = 1
vim.opt.completeopt = { "menuone", "popup", "noinsert" }

-- Robustness / quality of life
vim.opt.undofile = true
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.inccommand = "split"
vim.opt.confirm = true
vim.opt.autoread = true
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevelstart = 99
vim.opt.shortmess:append("c")
vim.opt.breakindent = true
vim.opt.smoothscroll = true
vim.opt.jumpoptions = "view"
if vim.fn.executable("rg") == 1 then
    vim.opt.grepprg = "rg --vimgrep --smart-case"
    vim.opt.grepformat = "%f:%l:%c:%m"
end

vim.g.have_nerd_font = false
