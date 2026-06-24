#!/bin/bash
# Installer for the SwiftBar Claude usage plugin.
# - ensures ccusage is installed (via npm)
# - copies the plugin into your SwiftBar plugin directory
# - refreshes SwiftBar
set -e

PLUGIN="claude_usage.30s.sh"
SRC="$(cd "$(dirname "$0")" && pwd)/$PLUGIN"

export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"

# 1. SwiftBar present?
if [ ! -d "/Applications/SwiftBar.app" ] && [ ! -d "$HOME/Applications/SwiftBar.app" ]; then
  echo "SwiftBar not found. Install it first:  brew install --cask swiftbar"
  exit 1
fi

# 2. ccusage present?
if ! command -v ccusage >/dev/null 2>&1; then
  echo "Installing ccusage (npm install -g ccusage)..."
  npm install -g ccusage
fi

# 3. Find SwiftBar's plugin directory (falls back to a sensible default)
PLUGIN_DIR="$(defaults read com.ameba.SwiftBar PluginDirectory 2>/dev/null || true)"
if [ -z "$PLUGIN_DIR" ]; then
  PLUGIN_DIR="$HOME/Documents/swiftbar-plugins"
  echo "No SwiftBar plugin directory set; using $PLUGIN_DIR"
  echo "Set it in SwiftBar > Preferences if you prefer another location."
fi
mkdir -p "$PLUGIN_DIR"

# 4. Install
cp "$SRC" "$PLUGIN_DIR/$PLUGIN"
chmod +x "$PLUGIN_DIR/$PLUGIN"
echo "Installed $PLUGIN -> $PLUGIN_DIR"

# 5. Refresh
open -a SwiftBar 2>/dev/null || true
open "swiftbar://refreshallplugins" 2>/dev/null || true
echo "Done. Look for the Claude logo in your menu bar."
