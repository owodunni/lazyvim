# Neovim Config

Personal Neovim configuration based on LazyVim, with shell aliases and Zellij integration.

## Setup

Run `./setup.sh` to install symlinks and shell integrations.

## Zellij Tab Rename Hook

The `post-checkout` git hook renames the current Zellij tab to the branch name on checkout. To install in a repo:

```bash
cp hooks/post-checkout /path/to/repo/.git/hooks/post-checkout
chmod +x /path/to/repo/.git/hooks/post-checkout
```

The hook is a no-op unless Zellij is installed and running. Safe to install in any repo — it won't affect coworkers.