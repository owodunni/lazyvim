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

-- This monorepo runs `strictTypeChecked` with `projectService: true`. Measured
-- on projects/esim/app/src/state/viewModel/plans.ts, warm server, content
-- changed between runs (i.e. what one edit actually costs):
--
--   full config                         786 ms
--   all 553 rules off, parser untouched  45 ms  <- the TS program is NOT the cost
--   full config + disableTypeChecked     56 ms  <- the 59 typed rules are
--
-- It is all-or-nothing: dropping a single typed rule saves ~40ms because the
-- next typed rule just pays the type checker instead.
--
-- Typed rules off in the editor, full set still enforced in CI. Enable vtsls
-- (`:LazyExtras` -> lang.typescript) for type errors -- tsserver is
-- incremental and does this in milliseconds.
--
-- Regenerate after a typescript-eslint upgrade:
--   node -e 'const t=require("typescript-eslint");console.log(Object.keys(
--     Object.assign({},...[].concat(t.configs.disableTypeChecked)
--     .map(c=>c.rules||{}))).map(r=>`  "${r}",`).join("\n"))'
local typed_rules = {
  "@typescript-eslint/await-thenable",
  "@typescript-eslint/consistent-return",
  "@typescript-eslint/consistent-type-exports",
  "@typescript-eslint/dot-notation",
  "@typescript-eslint/naming-convention",
  "@typescript-eslint/no-array-delete",
  "@typescript-eslint/no-base-to-string",
  "@typescript-eslint/no-confusing-void-expression",
  "@typescript-eslint/no-deprecated",
  "@typescript-eslint/no-duplicate-type-constituents",
  "@typescript-eslint/no-floating-promises",
  "@typescript-eslint/no-for-in-array",
  "@typescript-eslint/no-implied-eval",
  "@typescript-eslint/no-meaningless-void-operator",
  "@typescript-eslint/no-misused-promises",
  "@typescript-eslint/no-misused-spread",
  "@typescript-eslint/no-mixed-enums",
  "@typescript-eslint/no-redundant-type-constituents",
  "@typescript-eslint/no-unnecessary-boolean-literal-compare",
  "@typescript-eslint/no-unnecessary-condition",
  "@typescript-eslint/no-unnecessary-qualifier",
  "@typescript-eslint/no-unnecessary-template-expression",
  "@typescript-eslint/no-unnecessary-type-arguments",
  "@typescript-eslint/no-unnecessary-type-assertion",
  "@typescript-eslint/no-unnecessary-type-conversion",
  "@typescript-eslint/no-unnecessary-type-parameters",
  "@typescript-eslint/no-unsafe-argument",
  "@typescript-eslint/no-unsafe-assignment",
  "@typescript-eslint/no-unsafe-call",
  "@typescript-eslint/no-unsafe-enum-comparison",
  "@typescript-eslint/no-unsafe-member-access",
  "@typescript-eslint/no-unsafe-return",
  "@typescript-eslint/no-unsafe-type-assertion",
  "@typescript-eslint/no-unsafe-unary-minus",
  "@typescript-eslint/non-nullable-type-assertion-style",
  "@typescript-eslint/only-throw-error",
  "@typescript-eslint/prefer-destructuring",
  "@typescript-eslint/prefer-find",
  "@typescript-eslint/prefer-includes",
  "@typescript-eslint/prefer-nullish-coalescing",
  "@typescript-eslint/prefer-optional-chain",
  "@typescript-eslint/prefer-promise-reject-errors",
  "@typescript-eslint/prefer-readonly",
  "@typescript-eslint/prefer-readonly-parameter-types",
  "@typescript-eslint/prefer-reduce-type-parameter",
  "@typescript-eslint/prefer-regexp-exec",
  "@typescript-eslint/prefer-return-this-type",
  "@typescript-eslint/prefer-string-starts-ends-with",
  "@typescript-eslint/promise-function-async",
  "@typescript-eslint/related-getter-setter-pairs",
  "@typescript-eslint/require-array-sort-compare",
  "@typescript-eslint/require-await",
  "@typescript-eslint/restrict-plus-operands",
  "@typescript-eslint/restrict-template-expressions",
  "@typescript-eslint/return-await",
  "@typescript-eslint/strict-boolean-expressions",
  "@typescript-eslint/switch-exhaustiveness-check",
  "@typescript-eslint/unbound-method",
  "@typescript-eslint/use-unknown-in-catch-callback-variable",
}

local disable_typed = {}
for _, rule in ipairs(typed_rules) do
  disable_typed[rule] = "off"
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
              -- `options` is spread into the ESLint constructor and
              -- overrideConfig is appended last, so it beats the repo config.
              overrideConfig = { rules = disable_typed },
            },
          },
        },
      },
    },
  },
}
