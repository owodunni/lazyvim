return {
  {
    "renerocksai/telekasten.nvim",
    dependencies = { "nvim-telescope/telescope.nvim" },
    lazy = true,
    cmd = { "Telekasten" },
    keys = {
      { "<leader>z", "<cmd>Telekasten panel<CR>", desc = "Telekasten panel" },
      { "<leader>zf", "<cmd>Telekasten find_notes<CR>", desc = "Find notes" },
      { "<leader>zg", "<cmd>Telekasten search_notes<CR>", desc = "Search notes" },
      { "<leader>zd", "<cmd>Telekasten goto_today<CR>", desc = "Go to today" },
      { "<leader>zz", "<cmd>Telekasten follow_link<CR>", desc = "Follow link" },
      { "<leader>zn", "<cmd>Telekasten new_note<CR>", desc = "New note" },
      { "<leader>zc", "<cmd>Telekasten show_calendar<CR>", desc = "Show calendar" },
      { "<leader>zb", "<cmd>Telekasten show_backlinks<CR>", desc = "Show backlinks" },
      { "<leader>zI", "<cmd>Telekasten insert_img_link<CR>", desc = "Insert image link" },
      { "[[", "<cmd>Telekasten insert_link<CR>", mode = "i", desc = "Insert link" },
    },
    opts = function()
      local home = vim.fn.expand("~/Prog/journal")
      return {
        home = home,
        template_new_note = home .. "/templates/new_note.md",
        template_new_daily = home .. "/templates/new_daily.md",
        template_new_weekly = home .. "/templates/weekly_tk.md",
      }
    end,
  },
}
