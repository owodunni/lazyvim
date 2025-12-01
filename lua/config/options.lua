-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
-- :help options
local options = {
  conceallevel = 0, -- so that `` is visible in markdown files
  fileencoding = "utf-8", -- the encoding written to a file
  showtabline = 2, -- always show tabs
  swapfile = false, -- creates a swapfile
  expandtab = true, -- convert tabs to spaces
  wrap = true, -- display lines as one long line
  spelllang = "en_us",
  spell = true,
}

vim.g.mapleader = "\\"
vim.opt.shortmess:append("c")

for k, v in pairs(options) do
  vim.opt[k] = v
end

vim.cmd("set whichwrap+=<,>,[,],h,l")
vim.cmd([[set iskeyword+=-]]) -- Treat kebabcase words as a single word

-- Set root dir of nvim to the current directory https://github.com/LazyVim/LazyVim/discussions/2150#discussioncomment-7787591
--vim.g.root_spec = { "cwd" }
