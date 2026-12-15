# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is a Neovim configuration based on the LazyVim starter template. The configuration uses lazy.nvim for plugin management and extends LazyVim with custom settings and plugins.

## Architecture

### Entry Point
- `init.lua` - Bootstraps the configuration by requiring `config.lazy`

### Core Configuration Structure
```
lua/
├── config/          # Core configuration files
│   ├── lazy.lua     # Plugin manager setup and lazy.nvim bootstrap
│   ├── options.lua  # Vim options (loaded before plugins)
│   ├── keymaps.lua  # Custom keymaps (loaded on VeryLazy event)
│   └── autocmds.lua # Custom autocommands (loaded on VeryLazy event)
└── plugins/         # Plugin specifications (auto-imported by lazy.nvim)
    ├── theme.lua
    ├── git.lua
    ├── disabled.lua
    └── ...

plugin/after/        # Late-loading configurations
└── transparency.lua # UI transparency settings
```

### Plugin System
The configuration uses lazy.nvim's modular plugin system:
- LazyVim plugins are imported via `{ "LazyVim/LazyVim", import = "lazyvim.plugins" }`
- Custom plugins are placed in `lua/plugins/` as individual `.lua` files
- Each file in `lua/plugins/` should return a table (or array of tables) with plugin specifications
- Plugins are automatically imported via `{ import = "plugins" }` in `lua/config/lazy.lua:22`

### Key Customizations

**Leader Key**: Set to backslash `\` instead of the LazyVim default space (see `lua/config/options.lua:16`)

**Theme**: Rose Pine colorscheme with transparent background
- Theme configured in `lua/plugins/theme.lua`
- Transparency applied via `plugin/after/transparency.lua` which removes backgrounds from various UI elements

**Disabled Features**:
- Copilot is disabled (`lua/plugins/disabled.lua`)
- Animated scrolling is disabled in snacks.nvim

**Additional Plugins**:
- `owodunni/vim-gitcommit-issue-id` for git commit issue ID integration

**ESLint Configuration**:
- LazyVim ESLint extra enabled for linting support
- Configured in `lua/plugins/eslint.lua` with:
  - `v10_config_lookup_from_file` flag for proper monorepo config lookup
  - Auto-fix on save enabled via `EslintFixAll`
  - Flat config support (eslint.config.js/ts)
  - Working directories set to "auto" mode for nested configs
  - Smart `nodePath` detection: tries Rush autoinstaller (`common/autoinstallers/rush-lint/node_modules`) first, then falls back to global node_modules

## Making Changes

### Adding a New Plugin
Create a new file in `lua/plugins/` that returns a plugin spec:
```lua
return {
  "author/plugin-name",
  opts = {
    -- plugin options
  },
}
```

### Disabling a Plugin
Add it to `lua/plugins/disabled.lua` or create a separate file:
```lua
return {
  { "plugin/name", enabled = false },
}
```

### Modifying Options
Edit `lua/config/options.lua` - options are loaded before plugins start

### Custom Keymaps
Add keymaps to `lua/config/keymaps.lua` - loaded on VeryLazy event

## LazyVim Integration

This configuration extends LazyVim defaults. LazyVim provides:
- Default options: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
- Default keymaps: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
- Default autocmds: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua

When modifying configuration, be aware that LazyVim defaults are already set and may be overridden by files in `lua/config/`.

## Additional Configurations

This repository also manages shell aliases and other tool configurations beyond Neovim.

### Directory Structure
```
shell/
├── git.sh              # Git aliases and functions (sourced by ~/.zshrc)
├── claude.sh           # Claude Code environment variables (sourced by ~/.zshrc)
├── worktree-session.sh # Zellij launcher: one tab per git worktree
├── claude-notify.sh    # Claude Code hook: desktop notifications on task completion
└── claude-team.sh      # Agent Teams launcher: coordinated multi-agent Zellij session

config/
└── zellij/
    └── config.kdl      # Zellij terminal multiplexer configuration

setup.sh                # Installation script (run once to set up symlinks)
```

### Shell Aliases (`shell/git.sh`)
Git workflow aliases and functions originally from omarchy. Key aliases include:
- `gs`/`gg` - git status
- `ga`/`gap` - git add / git add -p
- `gc`/`gcm`/`gca` - git commit variants
- `gx`/`gxb` - git checkout / checkout -b
- `gr`/`gri`/`grc`/`gra` - git rebase commands
- `gl`/`gla`/`gll` - git log variants
- `gd`/`gdc` - git diff / diff --cached

**Worktree management aliases:**
- `gwl` - list worktrees
- `gwp` - prune stale worktrees
- `gw name [base]` - create worktree with new branch and cd into it (stored in `../.trees/`)
- `gwa branch` - add worktree for existing branch
- `gwrm name` - remove worktree
- `gwcd name` - jump to worktree
- `zw` - launch Zellij session with one tab per worktree (runs `worktree-session.sh`)

### Claude Code Integration

**Environment** (`shell/claude.sh`):
- Enables `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` for multi-agent coordination

**Notifications** (`shell/claude-notify.sh`):
- Hook script triggered when Claude Code finishes a task
- Sends `notify-send` desktop notification with the worktree/tab name
- Rings terminal bell as backup
- Auto-switches Zellij tab if running inside Zellij
- Configured as a `Stop` hook in `~/.claude/settings.json`

**Agent Teams** (`shell/claude-team.sh`):
- Launches a Zellij session with coordinated Claude Code instances
- Tab 1 ("lead"): team lead Claude session in the main worktree
- Additional tabs: one per worktree, each running Claude Code
- Each tab sets `ZELLIJ_TAB_NAME` for notification routing
- Usage: `claude-team.sh [project-path]`

### Zellij Configuration (`config/zellij/`)
Custom keybindings for the Zellij terminal multiplexer with `clear-defaults=true`. Uses vim-style navigation (hjkl) throughout.

### Herdr Customizations (`config/herdr-app/`)
Only the user's own Herdr files live here; `setup.sh` symlinks each into `~/.config/herdr-app/` (the rest of that folder is Herdr's):
- `AGENTS.local.md` - setup notes for agents
- `layouts/my-main.json` - clone of `main` using `my-changes`
- `mods/my-changes/` - Changes panel plus review notes (see its `RECIPE.md`)

### Setup Script
Run `./setup.sh` to:
1. Symlink `config/zellij` to `~/.config/zellij` (backs up existing config if present)
2. Add `source ~/.config/nvim/shell/git.sh` to `~/.zshrc` (if not already present)
3. Add `source ~/.config/nvim/shell/claude.sh` to `~/.zshrc`
4. Merge Claude Code hooks into `~/.claude/settings.json` (Stop + Notification)
5. Make all shell scripts executable

The script is idempotent and safe to run multiple times.
