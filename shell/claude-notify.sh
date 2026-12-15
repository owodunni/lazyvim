#!/bin/bash
# Claude Code hook script: sends desktop notification and switches Zellij tab.
# Reads hook JSON from stdin (required by hooks protocol).
# Usage: claude-notify.sh [event]
#   event: "stop" (default) or "notification"

INPUT=$(cat)
TAB_NAME="${ZELLIJ_TAB_NAME:-claude}"
EVENT="${1:-stop}"

# Choose message based on event type
if [ "$EVENT" = "notification" ]; then
  MSG="Waiting for input in $TAB_NAME"
  URGENCY="normal"
else
  MSG="Task finished in $TAB_NAME"
  URGENCY="critical"
fi

# Send desktop notification
#notify-send "Claude Code" "$MSG" --urgency="$URGENCY" -t 5000

# Ring terminal bell as backup
printf '\a'

# Auto-switch Zellij tab if in a Zellij session
if [ -n "$ZELLIJ" ]; then
  #zellij action go-to-tab-name "$TAB_NAME" 2>/dev/null || true
  :
fi
