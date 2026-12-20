#!/usr/bin/env bash
CONFIG="$HOME/.config/niri/config.kdl"

if grep -q '^[[:space:]]*// off // toggle-touchpad' "$CONFIG"; then
  sed -i 's|// off // toggle-touchpad|off // toggle-touchpad|' "$CONFIG"
else
  sed -i 's|off // toggle-touchpad|// off // toggle-touchpad|' "$CONFIG"
fi
