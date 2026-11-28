{
  description = "Nix flake for loup's dotfiles";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nixpkgs-claude-code.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
  };

  outputs = { nixpkgs, nixpkgs-claude-code, home-manager, nix-darwin, nix-homebrew, ... }:
    let
      pkgsMacSilicon = nixpkgs.legacyPackages."aarch64-darwin";
      pkgsMacIntel   = nixpkgs.legacyPackages."x86_64-darwin";
      pkgsLinux      = nixpkgs.legacyPackages."x86_64-linux";
      mkUnfreePkgs = system: import nixpkgs-claude-code { inherit system; config.allowUnfree = true; };
      claudeCodeMacSilicon = (mkUnfreePkgs "aarch64-darwin").claude-code;
      claudeCodeMacIntel   = (mkUnfreePkgs "x86_64-darwin").claude-code;
      claudeCodeLinux      = (mkUnfreePkgs "x86_64-linux").claude-code;
    in {
      darwinConfigurations = {
        "mac" = nix-darwin.lib.darwinSystem {
          specialArgs = { username = "loup"; };
          modules = [
            nix-homebrew.darwinModules.nix-homebrew
            ./darwin
          ];
        };
      };

      homeConfigurations = {
        "loup@mac" = home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsMacSilicon;
          extraSpecialArgs = { username = "loup"; homeDirectory = "/Users/loup"; claudeCodePkg = claudeCodeMacSilicon; };
          modules = [ ./home.nix ];
        };
        "loup@mac-intel" = home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsMacIntel;
          extraSpecialArgs = { username = "loup"; homeDirectory = "/Users/loup"; claudeCodePkg = claudeCodeMacIntel; };
          modules = [ ./home.nix ];
        };
        "loup@linux" = home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsLinux;
          extraSpecialArgs = { username = "loup"; homeDirectory = "/home/loup"; claudeCodePkg = claudeCodeLinux; };
          modules = [ ./home.nix ];
        };
      };
    };
}