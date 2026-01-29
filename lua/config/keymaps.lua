-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local opts = { noremap = true, silent = true }

-- Shorten function name
local keymap = vim.api.nvim_set_keymap

-- Fugitive
--keymap("n", "<leader>gs", ":Git<cr>", opts)
--keymap("n", "<leader>gb", ":Git blame<cr>", opts)
--keymap("n", "<leader>gd", ":Git diff<cr>", opts)

-- Normal --
-- Better window navigation
keymap("n", "<Down>", "<C-w>j", opts)
keymap("n", "<Up>", "<C-w>k", opts)
keymap("n", "<Right>", "<C-w>l", opts)
keymap("n", "<Left>", "<C-w>h", opts)
