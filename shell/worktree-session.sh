#!/bin/bash
# Launch a Zellij session with one tab per git worktree.
# Each tab has a vertical split: nvim on the left, terminal on the right.
#
# Usage: worktree-session.sh [project-path]
#   project-path  Path to the git repo (defaults to current directory)

set -e

PROJECT_DIR="${1:-.}"
PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"

# Verify it's a git repo
if ! git -C "$PROJECT_DIR" rev-parse --git-dir >/dev/null 2>&1; then
  echo "Error: $PROJECT_DIR is not a git repository" >&2
  exit 1
fi

# Collect worktrees: path and branch name
declare -a WT_PATHS
declare -a WT_NAMES

while IFS=' ' read -r wt_path _ wt_branch _; do
  WT_PATHS+=("$wt_path")
  wt_branch="${wt_branch#[}"; wt_branch="${wt_branch%]}"
  # Shorten alexanderp/GL-xxxx/1 → GL-xxxx
  if [[ $wt_branch =~ ([A-Z]+-[0-9]+) ]]; then
    wt_branch="${BASH_REMATCH[1]}"
  fi
  WT_NAMES+=("$wt_branch")
done < <(git -C "$PROJECT_DIR" worktree list)

if [ ${#WT_PATHS[@]} -eq 0 ]; then
  echo "No worktrees found." >&2
  exit 1
fi

# Generate a dynamic Zellij layout in /tmp
LAYOUT_FILE="$(mktemp /tmp/zellij-wt-layout-XXXXXX.kdl)"

{
  echo "layout {"
  echo "    default_tab_template {"
  echo "        pane size=1 borderless=true {"
  echo "            plugin location=\"zellij:tab-bar\""
  echo "        }"
  echo "        children"
  echo "        pane size=1 borderless=true {"
  echo "            plugin location=\"zellij:status-bar\""
  echo "        }"
  echo "    }"
  for i in "${!WT_PATHS[@]}"; do
    local_path="${WT_PATHS[$i]}"
    local_name="${WT_NAMES[$i]}"
    cat <<TABEOF
    tab name="$local_name" cwd="$local_path" {
        pane split_direction="vertical" {
            pane command="nvim" cwd="$local_path" size="65%"
            pane command="$HOME/.config/nvim/shell/claude-worktree.sh" cwd="$local_path" size="35%" {
                args "$local_name"
            }
        }
    }
TABEOF
  done
  cat <<TABEOF
    tab name="todo" {
        pane command="nvim" {
            args "$HOME/Prog/journal/TODO.md"
        }
    }
TABEOF
  echo "}"
} >"$LAYOUT_FILE"

# Derive session name from project directory
SESSION_NAME="wt-$(basename "$PROJECT_DIR")"

echo "Launching Zellij session '$SESSION_NAME' with ${#WT_PATHS[@]} worktree tab(s)..."

# Attach to live session, or replace dead one with fresh layout
SESSION_LINE="$(zellij list-sessions --no-formatting 2>/dev/null | grep "^$SESSION_NAME " || true)"
if [ -n "$SESSION_LINE" ]; then
  if echo "$SESSION_LINE" | grep -q "EXITED"; then
    # Dead session — delete and recreate with correct commands
    zellij delete-session "$SESSION_NAME" 2>/dev/null
  else
    exec zellij attach "$SESSION_NAME"
  fi
fi
exec zellij -c "$HOME/.config/zellij/config.kdl" --new-session-with-layout "$LAYOUT_FILE" --session "$SESSION_NAME"
