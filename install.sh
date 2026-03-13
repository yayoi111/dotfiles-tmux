#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# OS判定
if [[ "$(uname)" == "Darwin" ]]; then
  echo "Detected: macOS"
elif grep -qi microsoft /proc/version 2>/dev/null; then
  echo "Detected: WSL2"
else
  echo "Detected: Linux"
fi

# tmux がインストールされているか確認
if ! command -v tmux &>/dev/null; then
  echo "tmux is not installed."
  if grep -qi microsoft /proc/version 2>/dev/null || [[ "$(uname)" == "Linux" ]]; then
    echo "Install with: sudo apt install tmux"
  elif [[ "$(uname)" == "Darwin" ]]; then
    echo "Install with: brew install tmux"
  fi
  exit 1
fi

# TPM (Tmux Plugin Manager) をインストール
if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
  echo "Installing TPM..."
  git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
else
  echo "TPM already installed."
fi

# .tmux.conf をシンボリックリンクで配置
if [ -f "$HOME/.tmux.conf" ] || [ -L "$HOME/.tmux.conf" ]; then
  echo "Backing up existing ~/.tmux.conf to ~/.tmux.conf.bak"
  mv "$HOME/.tmux.conf" "$HOME/.tmux.conf.bak"
fi

ln -s "$SCRIPT_DIR/.tmux.conf" "$HOME/.tmux.conf"
echo "Linked $SCRIPT_DIR/.tmux.conf -> ~/.tmux.conf"

echo ""
echo "Done! Start tmux and press 'prefix + I' to install plugins."
