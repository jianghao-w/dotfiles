{
  description = "Ubuntu dotfiles managed with standalone Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { home-manager, nixpkgs, ... }:
    let
      # bootstrap.sh offers to rewrite this if your Ubuntu username differs.
      user = "jianghaowang";

      mkHome = system:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
          extraSpecialArgs = { inherit user; };
          modules = [ ./home.nix ];
        };
    in
    {
      homeConfigurations = {
        ubuntu-x86_64 = mkHome "x86_64-linux";
        ubuntu-aarch64 = mkHome "aarch64-linux";
      };
    };
}
