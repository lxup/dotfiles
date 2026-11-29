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

  # Homebrew refuses to run once Xcode is installed but its license isn't accepted.
  # Xcode comes from the App Store (homebrew.masApps), so accept it before Homebrew runs.
  system.activationScripts.preActivation.text = ''
    if [ -d /Applications/Xcode.app ]; then
      /usr/bin/xcodebuild -license accept >/dev/null 2>&1 || true
    fi
  '';

  # Touch ID for sudo (written to /etc/pam.d/sudo_local, survives macOS updates).
  security.pam.services.sudo_local.touchIdAuth = true;

  # Read the nix-darwin changelog before bumping.
  system.stateVersion = 6;
}
