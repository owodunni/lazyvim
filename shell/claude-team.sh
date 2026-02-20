#!/bin/bash
# Launch a Zellij session for Claude Code Agent Teams.
# Creates a lead tab in the main worktree and one tab per additional worktree,
# each running Claude Code with ZELLIJ_TAB_NAME set for notifications.
#
# Usage: claude-team.sh [project-path]
#   project-path  Path to the git repo (defaults to current directory)

set -e

PROJECT_DIR="${1:-.}"
PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"

# Verify it's a git repo
if ! git -C "$PROJECT_DIR" rev-parse --git-dir >/dev/null 2>&1; then
  echo "Error: $PROJECT_DIR is not a git repository" >&2
  exit 1
fi

# Collect worktrees
declare -a WT_PATHS
declare -a WT_NAMES

while IFS= read -r line; do
  wt_path="$(echo "$line" | awk '{print $1}')"
  WT_PATHS+=("$wt_path")
  WT_NAMES+=("$(basename "$wt_path")")
done < <(git -C "$PROJECT_DIR" worktree list)

if [ ${#WT_PATHS[@]} -eq 0 ]; then
  echo "No worktrees found." >&2
  exit 1
fi

# Generate Zellij layout
LAYOUT_FILE="$(mktemp /tmp/zellij-team-layout-XXXXXX.kdl)"

{
  echo "layout {"

  # Tab 1: Lead session in the main worktree
  local_path="${WT_PATHS[0]}"
  cat <<TABEOF
    tab name="lead" cwd="$local_path" {
        pane split_direction="vertical" {
            pane command="claude" args="--dangerously-skip-permissions" cwd="$local_path" size="60%" {
                env ZELLIJ_TAB_NAME "lead"
            }
            pane cwd="$local_path" {
                env ZELLIJ_TAB_NAME "lead"
            }
        }
    }
TABEOF

  # Remaining worktrees get their own tabs
  for i in "${!WT_PATHS[@]}"; do
    [ "$i" -eq 0 ] && continue
    local_path="${WT_PATHS[$i]}"
    local_name="${WT_NAMES[$i]}"
    cat <<TABEOF
    tab name="$local_name" cwd="$local_path" {
        pane split_direction="vertical" {
            pane command="claude" args="--dangerously-skip-permissions" cwd="$local_path" size="60%" {
                env ZELLIJ_TAB_NAME "$local_name"
            }
            pane cwd="$local_path" {
                env ZELLIJ_TAB_NAME "$local_name"
            }
        }
    }
TABEOF
  done

  echo "}"
} > "$LAYOUT_FILE"

SESSION_NAME="team-$(basename "$PROJECT_DIR")"

echo "Launching Agent Teams session '$SESSION_NAME' with ${#WT_PATHS[@]} tab(s)..."
echo "  Tab 1: lead (${WT_PATHS[0]})"
for i in "${!WT_PATHS[@]}"; do
  [ "$i" -eq 0 ] && continue
  echo "  Tab $((i+1)): ${WT_NAMES[$i]} (${WT_PATHS[$i]})"
done

exec zellij --session "$SESSION_NAME" --layout "$LAYOUT_FILE"
