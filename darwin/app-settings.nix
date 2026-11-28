# Per-app preferences (macOS `defaults` domains), applied on `darwin-rebuild switch`.
# Keys listed here are rewritten on every rebuild: change them here, not in the app,
# or the app's change is reverted next time. Capture an app's current settings with
# `defaults read <domain>`.
{ ... }:

{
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
      "featureAvailable.monitorCPU" = false;
      "featureAvailable.monitorDisk" = false;
      "featureAvailable.monitorGPU" = false;
      "featureAvailable.monitorMemory" = false;
      "featureAvailable.monitorNetwork" = false;
      "featureAvailable.monitorPower" = false;
      "featureAvailable.mouseButtonShortcuts" = false;
      "featureAvailable.mouseNavigation" = false;
      "featureAvailable.musicBlock" = false;
      "featureAvailable.pastePlain" = false;
      "featureAvailable.quickLauncher" = false;
      "featureAvailable.quickToggles" = false;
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
      "featureAvailable.uninstaller" = false;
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
  };
}
