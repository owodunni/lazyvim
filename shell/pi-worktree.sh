#!/bin/bash
# Wrapper for launching Pi Code in a worktree tab.
# Sets ZELLIJ_TAB_NAME for notification routing, then execs pi --continue.
# Usage: pi-worktree.sh <tab-name>

export ZELLIJ_TAB_NAME="${1:-claude}"
exec pi --continue
