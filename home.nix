{
  config,
  pkgs,
  username,
  homeDirectory,
  claudeCodePkg,
  ...
}:

{
  nixpkgs.config.allowUnfree = true;
  home.username = username;
  home.homeDirectory = homeDirectory;
  home.stateVersion = "23.11";
  home.packages =
    with pkgs;
    [
      git
      python3
      neovim
      zed-editor
      nixd
      nil
      nerd-fonts.jetbrains-mono
      nodejs
      pnpm
      bun
      claudeCodePkg
      deno

      # Shell utilities
      ripgrep # fast grep (nvim Telescope live grep)
      fd # fast find (nvim Telescope)
      lazygit # git TUI (nvim lazygit plugin)
      fzf # fuzzy finder
      tree

      # GitHub
      gh

      # Secrets (SOPS + age, used by homelab/platform)
      age
      sops

      # Kubernetes / Talos (homelab + platform repos)
      kubectl
      kubernetes-helm
      kustomize
      talosctl
      talhelper
      cilium-cli
      argocd

      # Rust (stable toolchain from nixpkgs)
      cargo
      rustc
      rustfmt
      clippy
      pkg-config # lets -sys crates (openssl-sys, ...) find C libraries

      # Cloudflare / object storage
      wrangler # Cloudflare CLI (Workers, R2 buckets: CORS, lifecycle, domains, ...)
      rclone # sync files with R2 and other S3-compatible storage

      # Misc
      ffmpeg
      wakeonlan
    ]
    ++ (
      if pkgs.stdenv.hostPlatform.isDarwin then
        [
          ghostty-bin
          # React Native / Expo (iOS: Xcode from the App Store; Android: Android Studio cask)
          fastlane
          cocoapods
          ruby
          watchman # file watcher used by Metro for fast reloads
          eas-cli # Expo Application Services (eas build, eas submit, eas login)
        ]
      else
        [
          ghostty
        ]
    );

  home.file = {
    ".config/nvim".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/nvim";
    ".config/starship.toml".source = ./config/starship.toml;

    ".config/zed/settings.json".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/zed/settings.json";
    ".config/zed/themes".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/zed/themes";
    # ".config/zed/keymap.json".source = ./config/zed/keymap.json;

    # Herdr app: only the user-owned files. The rest of ~/.config/herdr-app is
    # app state or shipped files that Herdr rewrites on every start.
    ".config/herdr-app/settings.json".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/herdr-app/settings.json";
    ".config/herdr-app/keys.json".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/herdr-app/keys.json";

    ".config/ghostty".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/ghostty";
  };

  programs.home-manager.enable = true;

  # Headers and .pc files of C libraries for Rust -sys crates (openssl-sys).
  # Nix keeps them in a separate "dev" output that home.packages doesn't install.
  home.sessionVariables.PKG_CONFIG_PATH = "${pkgs.openssl.dev}/lib/pkgconfig";

  # JDK 17 for Android builds (Gradle), the version React Native recommends (Azul Zulu).
  # Sets JAVA_HOME. On Linux, .zshrc points JAVA_HOME at the system JDK instead.
  programs.java = pkgs.lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    enable = true;
    package = pkgs.zulu17;
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;

    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    oh-my-zsh = {
      enable = true;
      plugins = [
        "git"
        "docker"
      ];
    };

    profileExtra = pkgs.lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''
      eval "$(/opt/homebrew/bin/brew shellenv)"
    '';

    initContent = builtins.readFile ./home/.zshrc;
  };
  programs.starship = {
    enable = true;
  };
}
