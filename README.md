# dotfiles

Declarative setup for macOS (Apple silicon) and Linux, built on Nix:

- **[nix-darwin](https://github.com/nix-darwin/nix-darwin)**: macOS system settings (keyboard, trackpad, Dock, Finder…), Touch ID for `sudo`
- **[nix-homebrew](https://github.com/zhaofengli/nix-homebrew)**: GUI apps from Homebrew casks and the Mac App Store
- **[home-manager](https://github.com/nix-community/home-manager)**: CLI tools and dotfiles (zsh, starship, Zed, Ghostty, Neovim, Herdr)

On macOS, a single command applies everything. On Linux, home-manager runs on its own.

## Install on a fresh Mac

1. Create your user account and sign in to the **App Store** (needed for App Store apps).
2. Check that `username` at the top of [`flake.nix`](flake.nix) matches your account name.
   The script stops if it doesn't.
3. Run:

   ```sh
   bash <(curl -fsSL https://raw.githubusercontent.com/lxup/dotfiles/main/install.sh)
   ```

[`install.sh`](install.sh) does the following. Each step is skipped if it is already done, so you can re-run it safely.

1. Installs the Xcode Command Line Tools (`git`).
2. Installs Nix with the official multi-user installer.
3. Clones this repository to `~/dotfiles`. Override with `DOTFILES_DIR` / `DOTFILES_REPO`.
4. Runs the first `darwin-rebuild switch`. It installs Homebrew, every app, the CLI tools and the dotfiles. The first run downloads a lot, and Xcode alone is about 15 GB.

Then **log out and back in**: keyboard layouts and trackpad gestures only apply on login.

<details>
<summary>Manual install (what the script runs)</summary>

```sh
xcode-select --install
sh <(curl -fsSL https://nixos.org/nix/install) --daemon
git clone https://github.com/lxup/dotfiles.git ~/dotfiles
sudo nix --extra-experimental-features 'nix-command flakes' \
  run nix-darwin/master#darwin-rebuild -- switch --flake ~/dotfiles#mac
```

If the switch stops with *"Unexpected files in /etc"*, rename the listed files with a `.before-nix-darwin` suffix and run it again. For example: `sudo mv /etc/nix/nix.conf /etc/nix/nix.conf.before-nix-darwin`.

</details>

## After install

Some things can't be automated:

| What | Why / how |
|---|---|
| **Menu bar apps** (Vorssaint, Syncthing…) | Homebrew installs apps but never launches them. Open each one once: it then adds itself to login items. Their declared preferences are already in place. |
| **Privacy permissions** | Accessibility, Screen Recording, Input Monitoring, Camera… are protected by macOS (TCC/SIP): they can't be declared or restored from a backup. Grant them in *System Settings → Privacy & Security* when an app asks (or when a feature doesn't work), then relaunch the app. |
| **OrbStack** | Open it once. It asks for your password to install the `docker` CLI. |
| **Android Studio** | First launch installs the Android SDK (`~/Library/Android/sdk`). Create an emulator in *Device Manager*. |
| **Apps without a cask** | Listed as comments in [`darwin/homebrew.nix`](darwin/homebrew.nix), with download links. Drivers that ship a system extension must be approved in *System Settings → Privacy & Security*. |
| **Account-based apps** | Sign in. Their settings sync from their own cloud. |

## Restore from a backup

The config installs apps and tools, but not credentials or app state. Copy these paths from a backup (Time Machine: open it from Finder, `⌘⇧.` shows hidden files) **before launching the related app**. Restore only what exists in your backup.

| Path | What it holds |
|---|---|
| `~/.ssh/` | SSH keys and config. Then run `chmod 700 ~/.ssh && chmod 600 ~/.ssh/id_*` |
| `~/.config/sops/age/` | age private keys used by SOPS. Then run `chmod 600 ~/.config/sops/age/*` |
| `~/.kube/` | kubeconfig and kubectl cache |
| `~/.talos/` | talosctl config |
| `~/.aws/` | AWS credentials and profiles |
| `~/.docker/config.json` | Container registry logins |
| `~/.npmrc` | npm registry tokens |
| `~/.gitconfig`, `~/.config/git/` | Git identity and settings (not managed by this repo) |
| `~/.config/gh/` | GitHub CLI settings (the token may live in the Keychain: run `gh auth login` if needed) |
| `~/.claude/`, `~/.claude.json` | Claude Code settings, memory and sessions |
| `~/Library/Application Support/Syncthing/` | Syncthing device identity, folders and peers. **Restore before the first launch** to keep the same device ID |
| Your code folders | Including untracked files such as `.env` and per-project kubeconfigs |

Don't restore files that this repo manages: `~/.zshrc`, `~/.config/{nvim,zed,ghostty}`, `~/.config/starship.toml`, `~/.config/herdr-app/{settings,keys}.json`. Home-manager links them from `~/dotfiles`.

## Day to day

```sh
# Apply changes (macOS): settings, apps, CLI tools and dotfiles
sudo darwin-rebuild switch --flake ~/dotfiles#mac

# Update all inputs (nixpkgs, home-manager, nix-darwin…), then apply
nix flake update --flake ~/dotfiles
sudo darwin-rebuild switch --flake ~/dotfiles#mac

# Roll back to the previous generation
sudo darwin-rebuild switch --rollback

# Linux (standalone home-manager)
home-manager switch --flake ~/dotfiles#loup@linux
```

Homebrew runs with `cleanup = "zap"`: **any cask or formula that isn't declared in `darwin/homebrew.nix` is uninstalled** on switch. Add apps there, not with `brew install`. Mac App Store apps are only ever installed, never removed.

## Layout

```
flake.nix               Inputs and outputs (darwinConfigurations.mac, homeConfigurations.*)
install.sh              Fresh-Mac bootstrap
darwin/
  default.nix           nix-darwin base: user, Nix settings, Touch ID for sudo
  macos.nix             macOS preferences (System Settings)
  homebrew.nix          Homebrew casks and Mac App Store apps
  app-settings.nix      Per-app preferences (macOS defaults domains)
home.nix                home-manager: packages, zsh, Java, dotfile links
home/.zshrc             Extra zsh config
config/                 App configs linked into ~/.config (nvim, zed, ghostty, starship, herdr-app)
```

### Where to add things

| To add… | Edit |
|---|---|
| A CLI tool | `home.packages` in [`home.nix`](home.nix) (search on [search.nixos.org](https://search.nixos.org/packages)) |
| A GUI app | `casks` in [`darwin/homebrew.nix`](darwin/homebrew.nix) (`brew search --cask <name>`) |
| A Mac App Store app | `masApps` in [`darwin/homebrew.nix`](darwin/homebrew.nix) (ID from the App Store URL) |
| A macOS setting | [`darwin/macos.nix`](darwin/macos.nix) ([option reference](https://nix-darwin.github.io/nix-darwin/manual/)) |
| An app's preferences | [`darwin/app-settings.nix`](darwin/app-settings.nix) (read the current values with `defaults read <domain>`) |
