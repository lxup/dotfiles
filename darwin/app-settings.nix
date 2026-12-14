# Per-app preferences (macOS `defaults` domains), applied on `darwin-rebuild switch`.
# Keys listed here are rewritten on every rebuild: change them here, not in the app,
# or the app's change is reverted next time. Capture an app's current settings with
# `defaults read <domain>`.
{ username, ... }:

let
  # --set-home: otherwise HOME stays /var/root and orbctl looks for its config there.
  asUser = ''launchctl asuser "$(id -u -- ${username})" sudo --user=${username} --set-home --'';
  orbctl = "/Applications/OrbStack.app/Contents/MacOS/bin/orbctl";
in
{
  # OrbStack (Docker): start at login. Its settings live in OrbStack's own config,
  # not in macOS defaults, so set them with orbctl, only when they differ.
  system.activationScripts.postActivation.text = ''
    if [ -x ${orbctl} ]; then
      if [ "$(${asUser} ${orbctl} config get app.start_at_login 2>/dev/null)" != "true" ]; then
        ${asUser} ${orbctl} config set app.start_at_login true || true
      fi
    fi
  '';

  system.defaults.CustomUserPreferences = {
    # Vorssaint (menu bar toolkit). featureAvailable.* = which modules are enabled.
    "com.vorssaint.utils" = {
      autoQuitEnabled = true;
      clipboardAutoClearDelaySeconds = 20;
      clipboardHistoryEnabled = true;
      clipboardHistoryLimit = 50;
      clipboardHistoryQuickPreview = false;
      clipboardHistoryShortcut = "shift+command:9";
      "featureAvailable.appUpdates" = false;
      "featureAvailable.autoQuit" = false;
      "featureAvailable.brightness" = false;
      "featureAvailable.cameraPreview" = false;
      "featureAvailable.cleaner" = false;
      "featureAvailable.cleaningMode" = true;
      "featureAvailable.clipboardHistory" = true;
      "featureAvailable.colorPicker" = false;
      "featureAvailable.commandBar" = false;
      "featureAvailable.diskImageInstaller" = false;
      "featureAvailable.dockClick" = true;
      "featureAvailable.dockPreview" = true;
      "featureAvailable.extraBrightness" = false;
      "featureAvailable.fanControl" = false;
      "featureAvailable.finderCutPaste" = true;
      "featureAvailable.finderRename" = false;
      "featureAvailable.focusFollowsMouse" = false;
      "featureAvailable.homebrew" = false;
      "featureAvailable.keepAwake" = false;
      "featureAvailable.keyboardDebounce" = false;
      "featureAvailable.mediaTools" = false;
      "featureAvailable.micMute" = false;
      "featureAvailable.middleClick" = false;
      "featureAvailable.mixer" = false;
      "featureAvailable.monitorCPU" = true;
      "featureAvailable.monitorDisk" = true;
      "featureAvailable.monitorGPU" = true;
      "featureAvailable.monitorMemory" = true;
      "featureAvailable.monitorNetwork" = true;
      "featureAvailable.monitorPower" = true;
      "featureAvailable.mouseButtonShortcuts" = false;
      "featureAvailable.mouseNavigation" = false;
      "featureAvailable.musicBlock" = false;
      "featureAvailable.pastePlain" = false;
      "featureAvailable.quickLauncher" = false;
      "featureAvailable.quickToggles" = true;
      "featureAvailable.radialMenu" = false;
      "featureAvailable.scratchpad" = false;
      "featureAvailable.screenOCR" = false;
      "featureAvailable.screenRecorder" = false;
      "featureAvailable.screenshot" = false;
      "featureAvailable.scrollInverter" = true;
      "featureAvailable.shelf" = false;
      "featureAvailable.smoothScroll" = false;
      "featureAvailable.soundOutputSwitcher" = false;
      "featureAvailable.superKey" = false;
      "featureAvailable.switcher" = true;
      "featureAvailable.textSnippets" = true;
      "featureAvailable.uninstaller" = true;
      "featureAvailable.urlCleaner" = true;
      "featureAvailable.windowLayout" = true;
      "featureAvailable.windowMaximizer" = true;
      featuresOnboardingVersion = 4;
      hasOnboarded = true;
      launchAtLoginWanted = true;
      menuBarHideIconWithMetrics = false;
      menuBarMetricAppearance = "values";
      mixerHeadphonesDisconnectSilenceAllowed = true;
      monitorIntervalSeconds = 2;
      monitorMemoryMetric = "used";
      monitorPwrPeripherals = false;
      monitorPwrTemperature = true;
      notchAgentsEnabled = true;
      notchKeyboardLightControlHidden = true;
      notchLiquidGlassEnabled = false;
      notchScratchpadControlHidden = true;
      notchSize = "spacious";
      onboardingStep = 0;
      scrollInverterEnabled = true;
      scrollInverterHorizontalEnabled = true;
      switcherPreviewSize = "normal";
      windowEdgeSnapEnabled = true;
    };

    # Search browser (searchbrowser.app). Its iCloud sync restores spaces, pins and
    # bookmarks, but not these display preferences (including `spaces` itself).
    "com.officecommun.search" = {
      # Not here: `agents` (Settings › About › Developer › "Let coding agents use Search").
      # Search resets it to off at launch unless it was switched on in Settings
      # (it leaves a mark in the keychain), so turn it on by hand once.
      WebAutomaticSpellingCorrectionEnabled = true;
      "address.shown" = true;
      autoscroll = false;
      "bookmarks.bar" = true;
      "bookmarks.iconsOnly" = false;
      "bookmarks.side" = true;
      "downloads.button" = true;
      "downloads.screenshots" = false;
      "float.away" = false;
      "float.leave" = false;
      "float.style" = "search";
      glyph = "icons";
      "home.theme" = "off";
      "home.tiles" = false;
      "inspector.chrome" = false;
      "layout.cards" = true;
      "layout.cardsFullScreen" = false;
      "links.little" = true;
      look = "system";
      "mail.webmail" = "none";
      "media.click" = false;
      "motion.downloads" = true;
      "motion.instant" = false;
      "pages.dusk" = false;
      "passwords.fill.prove" = true;
      "pins.commandNewTab" = true;
      "pins.list" = false;
      "scrollbars.fade" = true;
      sidebar = true;
      "sidebar.doorsUp" = false;
      "sidebar.foldButton" = true;
      "sidebar.foldIcons" = true;
      "sidebar.hides" = false;
      "sidebar.icons" = false;
      "sidebar.narrowIcons" = false;
      "sidebar.narrowed" = false;
      "sidebar.player" = true;
      "sidebar.position" = "left";
      "sidebar.roomy" = false;
      "sidebar.settled" = true;
      "sidebar.slides" = false;
      spaces = true;
      "spaces.commandNumbers" = true;
      "spaces.orderKept" = true;
      "start.fresh" = false;
      "tabs.address" = false;
      "tabs.give" = true;
      "tabs.highContrast" = true;
      "tabs.lazy" = false;
      "tabs.liquid" = false;
      "tabs.pinCounts" = true;
      "tabs.reading" = false;
      "tabs.shortcuts" = false;
      "tabs.sleep.dim" = false;
      welcomed = true;
      "window.glass" = false;
      "window.glass.style" = "frosted";
    };
  };
}
