#!/usr/bin/env bash
# install.sh — shx into ~/.local/bin, shx.conf into ~/.config/shx.conf, then the skill line.
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
BIN="$HOME/.local/bin"
CONF_DIR="$HOME/.config"
mkdir -p "$BIN" "$CONF_DIR"
cp "$DIR/bin/shx" "$BIN/shx"
chmod +x "$BIN/shx"
if [ -f "$CONF_DIR/shx.conf" ]; then
  echo "kept existing $CONF_DIR/shx.conf"
else
  cp "$DIR/shx.conf" "$CONF_DIR/shx.conf"
  echo "wrote $CONF_DIR/shx.conf"
fi
echo "installed $BIN/shx"
case ":$PATH:" in
  *":$BIN:"*) ;;
  *) echo "note: $BIN is not on PATH — add it: export PATH=\"\$HOME/.local/bin:\$PATH\"" ;;
esac
echo
echo "the skill, for agents that read skills:"
echo "  npx skills add samanvaya5/shell-native --skill shell"
