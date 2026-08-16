{ config, pkgs, user, ... }:

let
  dotfiles = "${config.home.homeDirectory}/.dotfiles";
in

{
  home.username = user;
  home.homeDirectory = "/home/${user}";
  home.stateVersion = "24.11";

  # Supply desktop integration such as font discovery on non-NixOS Linux.
  targets.genericLinux.enable = true;
  xdg.enable = true;

  home.packages = with pkgs; [
    # CLI tools
    ripgrep
    fd
    fzf
    jq
    lazygit
    neovim
    python312
    claude-code

    # Desktop and clipboard support. Neovim's unnamedplus works under both
    # Wayland and X11, and WezTerm is installed without a distro-specific repo.
    wezterm
    wl-clipboard
    xclip

    # Language servers for Neovim LSP
    lua-language-server
    pyright
    typescript-language-server
    marksman
    gopls
    rust-analyzer

    # Terminal font
    nerd-fonts.hack
  ];

  fonts.fontconfig.enable = true;
  home.sessionVariables.EDITOR = "nvim";

  programs.home-manager.enable = true;

  programs.zsh = {
    enable = true;
    # Preserve the stateVersion-era location and avoid a future default change.
    dotDir = config.home.homeDirectory;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    initContent = ''
      bindkey '^f' autosuggest-accept
    '';
    shellAliases = {
      ".." = "cd ..";
      add = "git add .";
      push = "git push";
      pull = "git pull";
      m = "git switch main";
      python = "python3";
      # Unsafe high-agency aliases intentionally remain disabled:
      # cc = "claude --dangerously-skip-permissions";
      # co = "codex --full-auto";
    };
  };

  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      format = "$directory$git_branch$git_status$cmd_duration$line_break$character";
      character = {
        success_symbol = "[❯](purple)";
        error_symbol = "[❯](red)";
      };
      cmd_duration.format = "[$duration]($style) ";
    };
  };

  # Edit in place: ~/.config points to the files in this repository.
  home.file.".config/wezterm".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/wezterm";
  home.file.".config/nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/nvim";
  home.file.".config/herdr".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/herdr";

  # Personal AI-agent settings remain opt-in. Review before enabling.
  # home.file.".claude/settings.json".source =
  #   config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.claude/settings.json";
  # home.file.".claude/CLAUDE.md".source =
  #   config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/AGENTS.md";
  # home.file.".codex/AGENTS.md".source =
  #   config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/AGENTS.md";
  # home.file.".config/opencode/AGENTS.md".source =
  #   config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/AGENTS.md";
}
