#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
ln -sfn "$DIR" "$HOME/.dotfiles"

case "$(uname -m)" in
  x86_64) TARGET="ubuntu-x86_64" ;;
  aarch64|arm64) TARGET="ubuntu-aarch64" ;;
  *) echo "Unsupported CPU architecture: $(uname -m)"; exit 1 ;;
esac

exec home-manager switch --flake "$DIR#$TARGET" -b before-nix
