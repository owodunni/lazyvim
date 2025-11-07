-- Function to find the appropriate node_modules path
local function get_node_path()
  -- Try to find git root
  local git_root = vim.fs.dirname(vim.fs.find(".git", { upward = true, path = vim.fn.getcwd() })[1])

  if git_root then
    -- Check for Rush autoinstaller
    local rush_path = git_root .. "/common/autoinstallers/rush-lint/node_modules"
    if vim.fn.isdirectory(rush_path) == 1 then
      return rush_path
    end
  end

  -- Fallback to global node_modules
  return "/home/alexanderp/.nvm/versions/node/v22.20.0/lib/node_modules"
end

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        eslint = {
          settings = {
            experimental = {
              useFlatConfig = true,
            },
            -- Help ESLint find config in subfolders (important for monorepos)
            workingDirectories = { mode = "auto" },
            -- Smart nodePath: Rush autoinstaller or global fallback
            nodePath = get_node_path(),
            -- Pass v10 flag to ESLint for proper config lookup from file location
            options = {
              flags = { "v10_config_lookup_from_file" },
            },
          },
        },
      },
    },
  },
}
