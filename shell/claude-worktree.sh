#!/bin/bash
# Wrapper for launching Claude Code in a worktree tab.
# Sets ZELLIJ_TAB_NAME for notification routing, then execs claude --resume.
# Usage: claude-worktree.sh <tab-name>

export ZELLIJ_TAB_NAME="${1:-claude}"
exec claude --resume
