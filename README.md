# Ubuntu dotfiles

Personal Ubuntu setup managed with standalone [Home Manager](https://github.com/nix-community/home-manager). This is the Linux counterpart to the macOS `main` branch.

## What it configures

- Nix user packages: Neovim, WezTerm, Claude Code, ripgrep, fd, fzf, jq, lazygit, Python, language servers, and Hack Nerd Font
- Clipboard support for Wayland (`wl-clipboard`) and X11 (`xclip`)
- zsh, aliases, and the Starship prompt
- Neovim and WezTerm configuration
- Herdr configuration (the Herdr binary itself must be installed separately)

The configuration supports x86-64 and ARM64 Ubuntu. It does not change Ubuntu system settings or install apt packages automatically.

## Prerequisites

On a fresh Ubuntu installation:

```sh
sudo apt update
sudo apt install -y git curl ca-certificates xz-utils
```

Clone this branch:

```sh
git clone --branch ubuntu https://github.com/jianghao-w/dotfiles.git
cd dotfiles
```

Review the files, then bootstrap:

```sh
./bootstrap.sh
```

The script installs Determinate Nix when necessary, creates `~/.dotfiles`, adjusts the configured username with permission, detects x86-64 versus ARM64, and performs the first Home Manager switch.

## Login shell

Home Manager installs and configures zsh, but changing the system login shell requires a stable path registered by Ubuntu. After bootstrap, optionally run:

```sh
sudo apt install -y zsh
chsh -s "$(command -v zsh)"
```

Log out and back in afterward. You may instead keep bash as the login shell and start `zsh` manually.

## Daily use

After editing the configuration:

```sh
./rebuild.sh
```

Validate without applying it:

```sh
nix flake check --no-build
nix build .#homeConfigurations.ubuntu-x86_64.activationPackage --dry-run
```

Use `ubuntu-aarch64` for an ARM64 machine.

## Files

- `flake.nix` — Linux nixpkgs and standalone Home Manager outputs
- `home.nix` — user packages, shell configuration, and managed links
- `bootstrap.sh` — first installation
- `rebuild.sh` — subsequent Home Manager switches
- `home/` — editable Neovim, WezTerm, and Herdr configuration

The links into `~/.config` are out-of-store symlinks, so editing files under `home/` takes effect directly. Changes to Nix packages or Home Manager options require `./rebuild.sh`.

## Notes

- Neovim's `unnamedplus` clipboard uses `wl-clipboard` on Wayland and `xclip` on X11.
- WezTerm's macOS blur setting is guarded and therefore ignored on Linux.
- Herdr session files, sockets, logs, and release metadata are runtime artifacts excluded by `.gitignore`.
- Claude settings and shared agent instructions are intentionally not installed until reviewed and explicitly enabled in `home.nix`.

## License

MIT No Attribution. See `LICENSE`.
