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
    {
      "<leader>cc",
      "<cmd>ClaudeCode<cr>",
      desc = "Claude Code",
    },
    {
      "<leader>cC",
      "<cmd>ClaudeCodeContinue<cr>",
      desc = "Claude Code (continue)",
    },
  },
  config = function()
    require("claude-code").setup({
      window = {
        position = "vertical",
      },
    })
  end,
}
