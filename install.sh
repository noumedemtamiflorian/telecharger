#!/usr/bin/env bash
set -euo pipefail

REPO_RAW="https://raw.githubusercontent.com/noumedemtamiflorian/telecharger/main/telecharger"
REPO_CMD_RAW="https://raw.githubusercontent.com/noumedemtamiflorian/telecharger/main/telecharger.cmd"

IS_WIN=0
case "$(uname -s 2>/dev/null)" in
    MINGW*|MSYS*|CYGWIN*) IS_WIN=1 ;;
esac

if [ -n "${TERMUX_VERSION:-}" ] || [ -d "/data/data/com.termux/files/usr" ]; then
    IS_TERMUX=1
    BIN_DIR="${PREFIX:-/data/data/com.termux/files/usr}/bin"
else
    IS_TERMUX=0
    BIN_DIR="$HOME/.local/bin"
fi

mkdir -p "$BIN_DIR"
DEST="$BIN_DIR/telecharger"

SRC_LOCAL=""
SRC_DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
    SRC_DIR="$SCRIPT_DIR"
    if [ -f "$SCRIPT_DIR/telecharger" ]; then
        SRC_LOCAL="$SCRIPT_DIR/telecharger"
    fi
fi

download_to() {
    local url="$1" out="$2"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$url" -o "$out"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$out" "$url"
    else
        echo "Erreur : curl ou wget est requis pour télécharger le script." >&2
        return 1
    fi
}

if [ -n "$SRC_LOCAL" ]; then
    if [ "$SRC_LOCAL" != "$DEST" ]; then
        cp "$SRC_LOCAL" "$DEST"
    fi
else
    TMP_FILE=$(mktemp 2>/dev/null || echo "${TMPDIR:-/tmp}/telecharger.install.$$")
    trap 'rm -f "$TMP_FILE"' EXIT
    download_to "$REPO_RAW" "$TMP_FILE"
    mv "$TMP_FILE" "$DEST"
fi

chmod +x "$DEST"

if [ "$IS_WIN" -eq 1 ]; then
    CMD_DEST="$BIN_DIR/telecharger.cmd"
    if [ -n "$SRC_DIR" ] && [ -f "$SRC_DIR/telecharger.cmd" ]; then
        if [ "$SRC_DIR/telecharger.cmd" != "$CMD_DEST" ]; then
            cp "$SRC_DIR/telecharger.cmd" "$CMD_DEST"
        fi
    else
        TMP_CMD=$(mktemp 2>/dev/null || echo "${TMPDIR:-/tmp}/telecharger.cmd.$$")
        if download_to "$REPO_CMD_RAW" "$TMP_CMD" 2>/dev/null; then
            mv "$TMP_CMD" "$CMD_DEST"
        else
            rm -f "$TMP_CMD"
        fi
    fi
fi

if [ "$IS_TERMUX" -eq 1 ]; then
    if command -v termux-fix-shebang >/dev/null 2>&1; then
        termux-fix-shebang "$DEST" >/dev/null 2>&1 || true
    fi
    echo "✅ telecharger installé dans $DEST"
    echo "💡 Astuce Termux : lance 'telecharger --install-share' pour activer 'Partager > Termux'."
else
    echo "✅ telecharger installé dans $DEST"
    if [[ ":$PATH:" != *":$BIN_DIR:"* ]]; then
        echo ""
        echo "⚠️  Ajoute $BIN_DIR à ton PATH pour lancer 'telecharger' de partout :"
        echo "   echo 'export PATH=\"\$HOME/.local/bin:\$PATH\"' >> ~/.bashrc"
        echo "   (ou ~/.zshrc sur macOS / Zsh, puis redémarre le terminal)"
    fi
fi

echo "🚀 Lance maintenant : telecharger"
