# macOS preferences (System Settings), captured from the current Mac.
# Most changes apply on the next `darwin-rebuild switch`; some (input sources,
# trackpad gestures) only after logging out and back in.
{ pkgs, username, ... }:

let
  # Apps installed by home-manager (nixpkgs) are linked here: a stable path,
  # unlike /nix/store, which changes on every update.
  hmApps = "/Users/${username}/Applications/Home Manager Apps";
in

{
  # Default web browser: Search (searchbrowser.app). Runs after Homebrew so the app
  # exists on a fresh Mac. macOS asks for confirmation the first time; once Search
  # is the default, defaultbrowser does nothing.
  #
  # Default terminal: Ghostty instead of Terminal.app. macOS has no "default
  # terminal" setting; it's the app that opens terminal scripts (.command, .tool)
  # and Unix executables. Folders and .sh files keep their usual apps.
  system.activationScripts.postActivation.text = ''
    asuser() { launchctl asuser "$(id -u -- ${username})" sudo --user=${username} --set-home -- "$@"; }

    if [ -d /Applications/Search.app ]; then
      asuser ${pkgs.defaultbrowser}/bin/defaultbrowser search || true
    fi

    if [ -d "${hmApps}/Ghostty.app" ]; then
      for type in com.apple.terminal.shell-script public.unix-executable .command .tool; do
        asuser ${pkgs.duti}/bin/duti -s com.mitchellh.ghostty "$type" all || true
      done
    fi

    # Sleep on AC power (-c): display off after 60 min, the Mac itself never sleeps.
    # Battery settings are left to macOS. nix-darwin's power.sleep.* can't tell
    # the two apart (it sets both), hence pmset.
    /usr/bin/pmset -c displaysleep 60 sleep 0
  '';

  system.defaults = {
    NSGlobalDomain = {
      # Keyboard: fast key repeat.
      InitialKeyRepeat = 15;
      KeyRepeat = 2;

      # Typing: no auto-capitalization, no "." on double space.
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = false;

      # Trackpad / scrolling.
      "com.apple.swipescrolldirection" = true; # natural scrolling
      "com.apple.trackpad.forceClick" = false;

      # Appearance: dark/light follows time of day.
      AppleInterfaceStyleSwitchesAutomatically = true;

      # Sidebar icon size: medium.
      NSTableViewDefaultSizeMode = 2;
    };

    # Applied to both the built-in and Bluetooth (Magic) trackpads.
    trackpad = {
      Clicking = true; # tap to click
      TrackpadRightClick = true; # two-finger secondary click
      TrackpadThreeFingerDrag = true;
      Dragging = false;
      DragLock = false;
      FirstClickThreshold = 1; # click pressure: medium
      SecondClickThreshold = 1;
      TrackpadThreeFingerTapGesture = 0; # no look-up on three-finger tap
    };

    hitoolbox.AppleFnUsageType = "Show Emoji & Symbols";

    dock = {
      autohide = true;
      autohide-delay = 0.0; # show the Dock instantly
      show-recents = true;
      orientation = "bottom";
      magnification = false;
      largesize = 16;
      tilesize = 39;
      showAppExposeGestureEnabled = false;
      wvous-br-corner = 14; # hot corner bottom-right: Quick Note

      # Dock content, in order. Every app must be installed by this config (or
      # ship with macOS), otherwise the Dock shows a "?" icon.
      persistent-apps = [
        "/System/Applications/Apps.app"
        "/Applications/Search.app"
        "${hmApps}/Zed.app"
        "${hmApps}/Ghostty.app"
        "/Applications/Herdr.app"
        "/Applications/WhatsApp.app"
        "/System/Applications/Messages.app"
        "/Applications/Element.app"
        "/Applications/OBS.app"
        "/System/Applications/Music.app"
        "/System/Applications/Podcasts.app"
        "/Applications/Discord.app"
        "/Applications/Plezy.app"
        "/System/Applications/Notes.app"
        "/Applications/Splice.app"
        "/Applications/Totalmix.app" # installed by hand with the RME driver
        "/System/Applications/System Settings.app"
      ];
    };

    menuExtraClock = {
      ShowDayOfWeek = true;
      ShowAMPM = true;
      ShowDate = 0; # when space allows
    };

    controlcenter.Sound = true; # always show volume in the menu bar

    finder = {
      FXPreferredViewStyle = "Nlsv"; # list view
      AppleShowAllFiles = true; # show hidden files (same as ⌘⇧.)
      ShowPathbar = true;
      ShowStatusBar = true;
      FXDefaultSearchScope = "SCcf"; # search the current folder
      NewWindowTarget = "Recents";
      ShowExternalHardDrivesOnDesktop = true;
      ShowHardDrivesOnDesktop = false;
      ShowRemovableMediaOnDesktop = true;
    };

    # Stage Manager and window tiling off.
    WindowManager = {
      GloballyEnabled = false;
      EnableTilingByEdgeDrag = false;
      EnableTiledWindowMargins = false;
      HideDesktop = true;
      AppWindowGroupingBehavior = true;
      StandardHideWidgets = false;
      StageManagerHideWidgets = false;
    };

    screencapture.target = "file";

    # Preferences without a dedicated nix-darwin option.
    CustomUserPreferences = {
      # Trackpad gestures (three-finger drag takes over three-finger swipes,
      # so Mission Control / Spaces / App Exposé use four fingers).
      "com.apple.AppleMultitouchTrackpad" = {
        TrackpadThreeFingerHorizSwipeGesture = 0;
        TrackpadThreeFingerVertSwipeGesture = 0;
        TrackpadFourFingerHorizSwipeGesture = 2;
        TrackpadFourFingerVertSwipeGesture = 2;
        TrackpadFourFingerPinchGesture = 2;
        TrackpadFiveFingerPinchGesture = 2;
        TrackpadTwoFingerFromRightEdgeSwipeGesture = 3; # Notification Center
      };
      "com.apple.driver.AppleBluetoothMultitouch.trackpad" = {
        TrackpadThreeFingerHorizSwipeGesture = 0;
        TrackpadThreeFingerVertSwipeGesture = 0;
        TrackpadFourFingerHorizSwipeGesture = 2;
        TrackpadFourFingerVertSwipeGesture = 2;
        TrackpadFourFingerPinchGesture = 2;
        TrackpadFiveFingerPinchGesture = 2;
        TrackpadTwoFingerFromRightEdgeSwipeGesture = 3;
      };

      # Keyboard layouts: ABC (US) + French.
      "com.apple.HIToolbox".AppleEnabledInputSources = [
        {
          InputSourceKind = "Keyboard Layout";
          "KeyboardLayout ID" = 252;
          "KeyboardLayout Name" = "ABC";
        }
        {
          InputSourceKind = "Keyboard Layout";
          "KeyboardLayout ID" = 1;
          "KeyboardLayout Name" = "French";
        }
        {
          "Bundle ID" = "com.apple.CharacterPaletteIM";
          InputSourceKind = "Non Keyboard Input Method";
        }
        {
          "Bundle ID" = "com.apple.PressAndHold";
          InputSourceKind = "Non Keyboard Input Method";
        }
      ];

      NSGlobalDomain."com.apple.mouse.scaling" = 1.0; # mouse tracking speed

      # Show mouse clicks in screen recordings.
      "com.apple.screencapture".showsClicks = true;
    };
  };
}
