#!/usr/bin/env bash
# Bootstrap the standalone Home Manager configuration on Ubuntu.
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

echo "==> Checking prerequisites"
for command in git curl; do
  if ! command -v "$command" >/dev/null 2>&1; then
    echo "    Missing $command. Install prerequisites first:"
    echo "    sudo apt update && sudo apt install -y git curl ca-certificates xz-utils"
    exit 1
  fi
done

echo "==> Installing Determinate Nix if needed"
if command -v nix >/dev/null 2>&1; then
  echo "    nix already installed, skipping"
else
  curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix \
    | sh -s -- install --no-confirm
  # shellcheck disable=SC1091
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi

echo "==> Symlinking this repository to ~/.dotfiles"
ln -sfn "$DIR" "$HOME/.dotfiles"

echo "==> Personalizing the configured username"
REAL_USER="$(id -un)"
FLAKE_USER="$(sed -nE 's/^[[:space:]]*user = "([^"]+)";.*/\1/p' "$DIR/flake.nix" | head -n1)"
if [ -z "$FLAKE_USER" ]; then
  echo '    Could not find the single user = line in flake.nix.'
  exit 1
elif [ "$FLAKE_USER" != "$REAL_USER" ]; then
  echo "    flake.nix uses \"$FLAKE_USER\", but your username is \"$REAL_USER\"."
  read -r -p "    Rewrite it to \"$REAL_USER\"? [y/N] " REPLY
  if [[ "$REPLY" =~ ^[Yy]$ ]]; then
    TEMP_FLAKE="$(mktemp)"
    sed -E 's/^([[:space:]]*user = ")[^"]+(";.*)/\1'"$REAL_USER"'\2/' \
      "$DIR/flake.nix" > "$TEMP_FLAKE"
    chmod --reference="$DIR/flake.nix" "$TEMP_FLAKE"
    mv "$TEMP_FLAKE" "$DIR/flake.nix"
  else
    echo "    Stopped. Update flake.nix before continuing."
    exit 1
  fi
fi

case "$(uname -m)" in
  x86_64) TARGET="ubuntu-x86_64" ;;
  aarch64|arm64) TARGET="ubuntu-aarch64" ;;
  *) echo "Unsupported CPU architecture: $(uname -m)"; exit 1 ;;
esac

echo "==> Applying Home Manager target $TARGET"
nix run github:nix-community/home-manager/release-26.05 -- \
  switch --flake "$DIR#$TARGET" -b before-nix

if [ "${SHELL:-}" != "/usr/bin/zsh" ] && [ "${SHELL:-}" != "/bin/zsh" ]; then
  echo
  echo "Home Manager configured zsh, but it is not your login shell."
  echo "For a stable system login shell, run:"
  echo "  sudo apt install -y zsh && chsh -s \"\$(command -v zsh)\""
  echo "Then log out and back in."
fi

echo "==> Done. Use ./rebuild.sh after future changes."
