# GUI apps, installed through Homebrew (casks) and the Mac App Store (mas).
# CLI tools belong in home.nix (nixpkgs), not here.
#
# cleanup = "zap": anything installed with Homebrew that is NOT listed below
# is uninstalled (with its preferences) on `darwin-rebuild switch`.
# Mac App Store apps are only installed, never removed.
{ username, ... }:

{
  # Installs and owns Homebrew itself (/opt/homebrew).
  nix-homebrew = {
    enable = true;
    user = username;
    autoMigrate = true; # take over an existing Homebrew install
  };

  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = false; # keep rebuilds fast and reproducible; run `brew update` by hand
      upgrade = false; # casks with auto_updates update themselves
      cleanup = "zap";
    };

    casks = [
      # Utilities
      "vorssaint" # menu bar: keep-awake, system monitor, volume mixer
      "keycastr" # show keystrokes on screen
      "syncthing-app" # Syncthing menu bar app (file sync between devices)
      "handy" # speech to text, runs locally (https://handy.computer)

      # Browser
      "search-browser" # https://searchbrowser.app

      # Dev
      "herdr-app" # Herdr desktop app (same .dmg as releases.herdr.dev)
      "orbstack" # Docker engine + docker/compose/buildx CLIs (replaces Docker Desktop)
      "android-studio" # Android SDK + emulator (SDK lands in ~/Library/Android/sdk)

      # Communication
      "whatsapp"
      "discord"
      "element"
      "telegram"

      # Media / streaming
      "obs"
      "vlc"
      "motrix" # download manager (HTTP, BitTorrent, magnet). Debrid: "AllDebrid Resolver" in its Extensions tab
      "plezy" # Plex/Jellyfin client (https://plezy.app)
      "mkvtoolnix-app"

      # Music production
      "splice"
      "auto-tune-central" # Antares Central (installs Antares plugins)
      "soundtoys" # Soundtoys 5 bundle (all plugins, all formats); licensed through iLok
      "ilok-license-manager" # iLok license activation (Soundtoys and other iLok plugins)
      "ua-connect" # Universal Audio installer and license manager (UADx plugins)
      # RME Fireface driver + TotalMix FX: no cask (DriverKit extension that must be
      # approved by hand). Download from https://rme-audio.de/downloads.html

      # Elgato
      "elgato-stream-deck"
      "elgato-camera-hub"
      "elgato-control-center"
    ];

    # Requires being signed in to the App Store before the first rebuild.
    # IDs: `mas search <name>` or `mdls -raw -name kMDItemAppStoreAdamID /Applications/X.app`
    masApps = {
      "Bitwarden" = 1352778147;
      "WireGuard" = 1451685025;
      "The Unarchiver" = 425424353;
      "Wappalyzer" = 1520333300;
      "Xcode" = 497799835; # ~15 GB, the first rebuild takes a while
    };
  };
}
