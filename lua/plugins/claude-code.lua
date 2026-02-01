return {
  "greggh/claude-code.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim", -- Required for git operations
  },
  lazy = true,
  cmd = { "ClaudeCode", "ClaudeCodeResume" },
  keys = {
    {
      "<leader>cu",
      "<cmd>ClaudeCodeResume<cr>",
      desc = "Claude Code (resume)",
    },
  },
  config = function()
    require("claude-code").setup({
      window = {
        position = "vertical",
      },
      -- Keymaps
      keymaps = {
        toggle = {
          normal = "<C-,>", -- Normal mode keymap for toggling Claude Code, false to disable
          terminal = "<C-,>", -- Terminal mode keymap for toggling Claude Code, false to disable
          variants = {},
        },
      },
    })
  end,
}
