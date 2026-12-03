#!/usr/bin/env bash
set -e

INSTALL_DEV=0
for arg in "$@"; do
  case "$arg" in
    --dev) INSTALL_DEV=1 ;;
  esac
done

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Updating package repositories..."
pkg update -y && pkg upgrade -y
pkg install -y git fish micro

if [ -f "$DOTFILES_DIR/pkglist.txt" ]; then
  echo "==> Installing packages from pkglist.txt..."
  while IFS= read -r pkg_name || [ -n "$pkg_name" ]; do
    [ -z "$pkg_name" ] && continue
    [[ "$pkg_name" =~ ^# ]] && continue
    pkg install -y "$pkg_name" || echo "Skipped unavailable package: $pkg_name"
  done < "$DOTFILES_DIR/pkglist.txt"
fi

if [ "$INSTALL_DEV" -eq 1 ]; then
  echo "==> Installing --dev C/C++, Python, and systems packages..."
  for dev_pkg in clang cmake ninja gdb python ripgrep; do
    pkg install -y "$dev_pkg" || echo "Skipped unavailable dev package: $dev_pkg"
  done
fi

echo "==> Creating target directories..."
mkdir -p "$HOME/.termux" "$HOME/.config/fish" "$HOME/.config/micro" "$HOME/bin" "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

[ -d "$DOTFILES_DIR/.termux" ] && cp -rf "$DOTFILES_DIR/.termux/." "$HOME/.termux/"
[ -d "$DOTFILES_DIR/.config/fish" ] && cp -rf "$DOTFILES_DIR/.config/fish/." "$HOME/.config/fish/"
[ -d "$DOTFILES_DIR/.config/micro" ] && cp -rf "$DOTFILES_DIR/.config/micro/." "$HOME/.config/micro/"

if [ -d "$DOTFILES_DIR/bin" ]; then
  cp -rf "$DOTFILES_DIR/bin/." "$HOME/bin/"
  chmod +x "$HOME/bin/"* 2>/dev/null || true
fi

if [ -f "$DOTFILES_DIR/.ssh/config.template" ] && [ ! -f "$HOME/.ssh/config.template" ]; then
  cp -f "$DOTFILES_DIR/.ssh/config.template" "$HOME/.ssh/config.template"
  chmod 600 "$HOME/.ssh/config.template"
fi

if command -v git >/dev/null 2>&1; then
  git config --global pull.rebase true || true
fi

if command -v fish >/dev/null 2>&1 && command -v chsh >/dev/null 2>&1; then
  chsh -s fish || true
fi

if command -v termux-reload-settings >/dev/null 2>&1; then
  termux-reload-settings || true
fi

echo "==> Done! Close and reopen Termux to load your shell and theme."
