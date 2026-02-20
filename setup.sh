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

echo -e "${BLUE}Setting up configs from ${SCRIPT_DIR}${NC}"
echo

# --- Zellij Configuration ---
echo -e "${BLUE}[1/2] Zellij configuration${NC}"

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

# --- Shell Git Aliases ---
echo -e "${BLUE}[2/2] Git aliases (shell/git.sh)${NC}"

GIT_SOURCE_LINE="source ${SCRIPT_DIR}/shell/git.sh"
ZSHRC="${HOME}/.zshrc"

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

echo
echo -e "${GREEN}Setup complete!${NC}"
echo
echo -e "To apply changes now, run:"
echo -e "  ${BLUE}source ~/.zshrc${NC}"
