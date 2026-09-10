-- vtsls tuning for the web-core Rush monorepo.
--
-- Three things make tsserver crawl here, all confirmed against
-- projects/esim/app/src/state/viewModel/plans.ts:
--
-- 1. File watching. Neovim on Linux deliberately does NOT advertise
--    `workspace/didChangeWatchedFiles.dynamicRegistration` (see
--    runtime/lua/vim/lsp/protocol.lua -- "all the current backends are too
--    limited"), so vtsls logs "Falling back to legacy node.js based file
--    watching" and tsserver recursively fs.watch()es the whole workspace,
--    `common/temp/node_modules/.pnpm` included. `watchOptions` below picks a
--    strategy that does not melt, instead of leaving it on the "vscode"
--    default that cannot work here.
-- 2. `includePackageJsonAutoImports = "auto"` makes tsserver read every
--    package.json in the workspace to build auto-import candidates. Rush has
--    ~30 projects plus the pnpm store. Off; imports still complete from
--    anything already reachable through the tsconfig paths.
-- 3. root_dir. Upstream anchors vtsls at the lockfile/.git, i.e. the whole
--    worktree. Anchoring at the nearest tsconfig.json keeps the workspace to
--    one Rush project, and makes `autoUseWorkspaceTsdk` find the project's
--    own typescript (5.8.3) instead of falling back to vtsls' bundled copy.

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        vtsls = {
          -- Nearest tsconfig wins; fall back to upstream's repo-root markers.
          root_dir = function(bufnr, on_dir)
            local fname = vim.api.nvim_buf_get_name(bufnr)
            on_dir(
              vim.fs.root(fname, { "tsconfig.json", "jsconfig.json" })
                or vim.fs.root(fname, { "package.json" })
                or vim.fs.root(fname, { ".git" })
                or vim.fn.getcwd()
            )
          end,
          settings = {
            typescript = {
              tsserver = {
                -- Native inotify for files, dynamic queue for trees. The
                -- default ("vscode") needs a client watcher nvim/Linux does
                -- not provide, so it silently degrades to polling everything.
                watchOptions = {
                  watchFile = "useFsEvents",
                  watchDirectory = "dynamicPriorityPolling",
                  fallbackPolling = "dynamicPriorityPolling",
                },
                maxTsServerMemory = 8192,
              },
              preferences = {
                includePackageJsonAutoImports = "off",
              },
              -- LazyVim turns the full set on. Every one is a per-viewport
              -- semantic request on top of whatever you are actually doing.
              inlayHints = {
                enumMemberValues = { enabled = false },
                functionLikeReturnTypes = { enabled = false },
                parameterNames = { enabled = "none" },
                parameterTypes = { enabled = false },
                propertyDeclarationTypes = { enabled = false },
                variableTypes = { enabled = false },
              },
            },
            javascript = {
              inlayHints = {
                enumMemberValues = { enabled = false },
                functionLikeReturnTypes = { enabled = false },
                parameterNames = { enabled = "none" },
                parameterTypes = { enabled = false },
                propertyDeclarationTypes = { enabled = false },
                variableTypes = { enabled = false },
              },
            },
          },
        },
      },
    },
  },
}
