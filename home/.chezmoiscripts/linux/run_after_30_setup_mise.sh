#!/usr/bin/env bash

set -eufo pipefail

MISE_BIN="$HOME/.local/bin/mise"
COMP_DIR="$HOME/.local/share/zsh/site-functions"

if [ ! -x "$MISE_BIN" ]; then
    exit 0
fi

echo "Configurando autocompletados para mise..."
# --install coloca el _mise en ~/.local/share/zsh/site-functions
"$MISE_BIN" completion zsh --install

if [ -f "$HOME/.config/mise/config.toml" ]; then
    "$MISE_BIN" install --yes
fi

mkdir -p "$COMP_DIR"

if [ ! -f "$COMP_DIR/_gh" ] && "$MISE_BIN" which gh >/dev/null 2>&1; then
    "$MISE_BIN" x -- gh completion -s zsh > "$COMP_DIR/_gh"
fi

if [ ! -f "$COMP_DIR/_glab" ] && "$MISE_BIN" which glab >/dev/null 2>&1; then
    "$MISE_BIN" x -- glab completion -s zsh > "$COMP_DIR/_glab"
fi

if [ ! -f "$COMP_DIR/_zellij" ] && "$MISE_BIN" which zellij >/dev/null 2>&1; then
    "$MISE_BIN" x -- zellij setup --generate-completion zsh > "$COMP_DIR/_zellij"
fi
