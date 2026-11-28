# nix-darwin: system-level configuration for macOS.
# Apply with: darwin-rebuild switch --flake ~/dotfiles#mac
{ username, ... }:

{
  imports = [
    ./macos.nix
    ./homebrew.nix
    ./app-settings.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";

  # User-scoped `system.defaults` (Dock, Finder, trackpad...) are written for this user.
  system.primaryUser = username;

  users.users.${username}.home = "/Users/${username}";

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Touch ID for sudo (written to /etc/pam.d/sudo_local, survives macOS updates).
  security.pam.services.sudo_local.touchIdAuth = true;

  # Read the nix-darwin changelog before bumping.
  system.stateVersion = 6;
}
