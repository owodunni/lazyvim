#!/bin/bash
# Setup script for unified config repository
# Safe to run multiple times (idempotent)

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Get the directory where this script lives
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZSHRC="${HOME}/.zshrc"
STEP=1
TOTAL=8

echo -e "${BLUE}Setting up configs from ${SCRIPT_DIR}${NC}"
echo

# --- Zellij Configuration ---
echo -e "${BLUE}[${STEP}/${TOTAL}] Zellij configuration${NC}"

ZELLIJ_SOURCE="${SCRIPT_DIR}/config/zellij"
ZELLIJ_TARGET="${HOME}/.config/zellij"

if [ -L "$ZELLIJ_TARGET" ]; then
    # It's a symlink - check if it points to the right place
    CURRENT_LINK="$(readlink "$ZELLIJ_TARGET")"
    if [ "$CURRENT_LINK" = "$ZELLIJ_SOURCE" ]; then
        echo -e "${GREEN}  ✓ Zellij symlink already correct${NC}"
    else
        echo -e "${YELLOW}  ! Zellij symlink exists but points to: ${CURRENT_LINK}${NC}"
        echo -e "${YELLOW}    Updating to point to: ${ZELLIJ_SOURCE}${NC}"
        rm "$ZELLIJ_TARGET"
        ln -s "$ZELLIJ_SOURCE" "$ZELLIJ_TARGET"
        echo -e "${GREEN}  ✓ Zellij symlink updated${NC}"
    fi
elif [ -e "$ZELLIJ_TARGET" ]; then
    # It exists but is not a symlink - back it up
    BACKUP="${ZELLIJ_TARGET}.backup.$(date +%Y%m%d_%H%M%S)"
    echo -e "${YELLOW}  ! Existing zellij config found, backing up to: ${BACKUP}${NC}"
    mv "$ZELLIJ_TARGET" "$BACKUP"
    ln -s "$ZELLIJ_SOURCE" "$ZELLIJ_TARGET"
    echo -e "${GREEN}  ✓ Zellij symlink created${NC}"
else
    # Doesn't exist - create parent dir if needed and symlink
    mkdir -p "$(dirname "$ZELLIJ_TARGET")"
    ln -s "$ZELLIJ_SOURCE" "$ZELLIJ_TARGET"
    echo -e "${GREEN}  ✓ Zellij symlink created${NC}"
fi

STEP=$((STEP + 1))

# --- Shell Git Aliases ---
echo -e "${BLUE}[${STEP}/${TOTAL}] Git aliases (shell/git.sh)${NC}"

GIT_SOURCE_LINE="source ${SCRIPT_DIR}/shell/git.sh"

# Check for old omarchy source line
OLD_OMARCHY_PATTERN="source.*omarchy.*bash/git"
if grep -qE "$OLD_OMARCHY_PATTERN" "$ZSHRC" 2>/dev/null; then
    echo -e "${YELLOW}  ! Warning: Found old omarchy git source in ~/.zshrc${NC}"
    echo -e "${YELLOW}    You may want to remove it manually:${NC}"
    grep -nE "$OLD_OMARCHY_PATTERN" "$ZSHRC" | while read line; do
        echo -e "${YELLOW}      $line${NC}"
    done
fi

# Add source line if not present
if grep -qF "$GIT_SOURCE_LINE" "$ZSHRC" 2>/dev/null; then
    echo -e "${GREEN}  ✓ Git aliases already sourced in ~/.zshrc${NC}"
else
    echo "" >> "$ZSHRC"
    echo "# Git aliases from nvim config repo" >> "$ZSHRC"
    echo "$GIT_SOURCE_LINE" >> "$ZSHRC"
    echo -e "${GREEN}  ✓ Added git aliases source to ~/.zshrc${NC}"
fi

STEP=$((STEP + 1))

# --- Claude Code Environment ---
echo -e "${BLUE}[${STEP}/${TOTAL}] Claude Code environment (shell/claude.sh)${NC}"

CLAUDE_SOURCE_LINE="source ${SCRIPT_DIR}/shell/claude.sh"

if grep -qF "$CLAUDE_SOURCE_LINE" "$ZSHRC" 2>/dev/null; then
    echo -e "${GREEN}  ✓ Claude env already sourced in ~/.zshrc${NC}"
else
    echo "" >> "$ZSHRC"
    echo "# Claude Code environment from nvim config repo" >> "$ZSHRC"
    echo "$CLAUDE_SOURCE_LINE" >> "$ZSHRC"
    echo -e "${GREEN}  ✓ Added Claude env source to ~/.zshrc${NC}"
fi

STEP=$((STEP + 1))

# --- Desktop Notifications Dependency ---
echo -e "${BLUE}[${STEP}/${TOTAL}] Desktop notifications (libnotify)${NC}"

if command -v notify-send >/dev/null 2>&1; then
    echo -e "${GREEN}  ✓ notify-send already installed${NC}"
else
    echo -e "${YELLOW}  Installing libnotify-bin...${NC}"
    sudo apt install -y libnotify-bin 2>/dev/null && \
        echo -e "${GREEN}  ✓ libnotify-bin installed${NC}" || \
        echo -e "${YELLOW}  ! Failed to install. Run manually: sudo apt install libnotify-bin${NC}"
fi

STEP=$((STEP + 1))

# --- Claude Code Hooks ---
echo -e "${BLUE}[${STEP}/${TOTAL}] Claude Code hooks (~/.claude/settings.json)${NC}"

CLAUDE_SETTINGS="${HOME}/.claude/settings.json"
NOTIFY_SCRIPT="${SCRIPT_DIR}/shell/claude-notify.sh"

mkdir -p "$(dirname "$CLAUDE_SETTINGS")"

if [ -f "$CLAUDE_SETTINGS" ]; then
    # Check if hooks are already configured
    if grep -q "claude-notify.sh" "$CLAUDE_SETTINGS" 2>/dev/null; then
        echo -e "${GREEN}  ✓ Claude Code hooks already configured${NC}"
    else
        # Merge hooks into existing settings using a temp file and jq (or python fallback)
        if command -v jq >/dev/null 2>&1; then
            HOOKS_JSON=$(cat <<HOOKEOF
{
  "Stop": [
    {
      "hooks": [
        {
          "type": "command",
          "command": "$NOTIFY_SCRIPT"
        }
      ]
    }
  ],
  "Notification": [
    {
      "hooks": [
        {
          "type": "command",
          "command": "$NOTIFY_SCRIPT notification"
        }
      ]
    }
  ]
}
HOOKEOF
            )
            TMP_SETTINGS="$(mktemp)"
            jq --argjson hooks "$HOOKS_JSON" '.hooks = $hooks' "$CLAUDE_SETTINGS" > "$TMP_SETTINGS"
            mv "$TMP_SETTINGS" "$CLAUDE_SETTINGS"
            echo -e "${GREEN}  ✓ Claude Code hooks added via jq${NC}"
        elif command -v python3 >/dev/null 2>&1; then
            python3 -c "
import json, sys
with open('$CLAUDE_SETTINGS') as f:
    settings = json.load(f)
settings['hooks'] = {
    'Stop': [{'hooks': [{'type': 'command', 'command': '$NOTIFY_SCRIPT'}]}],
    'Notification': [{'hooks': [{'type': 'command', 'command': \"notify-send 'Claude Code' 'Waiting for your input' --urgency=normal\"}]}]
}
with open('$CLAUDE_SETTINGS', 'w') as f:
    json.dump(settings, f, indent=2)
"
            echo -e "${GREEN}  ✓ Claude Code hooks added via python3${NC}"
        else
            echo -e "${YELLOW}  ! Neither jq nor python3 found. Please manually add hooks to ${CLAUDE_SETTINGS}${NC}"
            echo -e "${YELLOW}    See shell/claude-notify.sh for the hook script path${NC}"
        fi
    fi
else
    # Create new settings with hooks
    cat > "$CLAUDE_SETTINGS" <<SETTINGSEOF
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "$NOTIFY_SCRIPT"
          }
        ]
      }
    ],
    "Notification": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "$NOTIFY_SCRIPT notification"
          }
        ]
      }
    ]
  }
}
SETTINGSEOF
    echo -e "${GREEN}  ✓ Claude Code settings created with hooks${NC}"
fi

STEP=$((STEP + 1))

# --- Global Git Hooks ---
echo -e "${BLUE}[${STEP}/${TOTAL}] Global git hooks${NC}"

HOOKS_SOURCE="${SCRIPT_DIR}/shell/git-hooks"
HOOKS_TARGET="${HOME}/.config/git/hooks"

if [ -d "$HOOKS_TARGET" ] && [ "$(readlink "$HOOKS_TARGET" 2>/dev/null)" = "$HOOKS_SOURCE" ]; then
    echo -e "${GREEN}  ✓ Global hooks symlink already correct${NC}"
else
    mkdir -p "$(dirname "$HOOKS_TARGET")"
    if [ -e "$HOOKS_TARGET" ]; then
        BACKUP="${HOOKS_TARGET}.backup.$(date +%Y%m%d_%H%M%S)"
        echo -e "${YELLOW}  ! Existing hooks dir found, backing up to: ${BACKUP}${NC}"
        mv "$HOOKS_TARGET" "$BACKUP"
    fi
    ln -s "$HOOKS_SOURCE" "$HOOKS_TARGET"
    git config --global core.hooksPath "$HOOKS_TARGET"
    echo -e "${GREEN}  ✓ Global hooks symlink created and core.hooksPath set${NC}"
fi

STEP=$((STEP + 1))

# --- Herdr Customizations ---
echo -e "${BLUE}[${STEP}/${TOTAL}] Herdr customizations (config/herdr-app)${NC}"

# Link individual entries: the rest of ~/.config/herdr-app is Herdr's own.
# No backup on conflict: a stray copy in mods/ would load as another mod.
for rel in AGENTS.local.md layouts/my-main.json mods/my-changes; do
    src="${SCRIPT_DIR}/config/herdr-app/${rel}"
    dst="${HOME}/.config/herdr-app/${rel}"
    if [ "$(readlink "$dst")" = "$src" ]; then
        echo -e "${GREEN}  ✓ ${rel} already linked${NC}"
    elif [ -e "$dst" ]; then
        echo -e "${YELLOW}  ! ${dst} exists and is not our symlink; move it into the repo and re-run${NC}"
    else
        mkdir -p "$(dirname "$dst")"
        ln -s "$src" "$dst"
        echo -e "${GREEN}  ✓ ${rel} linked${NC}"
    fi
done

STEP=$((STEP + 1))

# --- Make Scripts Executable ---
echo -e "${BLUE}[${STEP}/${TOTAL}] Making scripts executable${NC}"

chmod +x "${SCRIPT_DIR}/shell/worktree-session.sh" \
         "${SCRIPT_DIR}/shell/claude-notify.sh" \
         "${SCRIPT_DIR}/shell/claude-team.sh" \
         2>/dev/null || true
echo -e "${GREEN}  ✓ All scripts are executable${NC}"

echo
echo -e "${GREEN}Setup complete!${NC}"
echo
echo -e "To apply changes now, run:"
echo -e "  ${BLUE}source ~/.zshrc${NC}"
