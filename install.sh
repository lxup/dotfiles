#!/usr/bin/env bash
#
# Bootstrap a fresh Mac (Apple silicon) with these dotfiles.
#
#   bash <(curl -fsSL https://raw.githubusercontent.com/lxup/dotfiles/main/install.sh)
#
# Steps (each one is skipped when already done, so the script can be re-run):
#   1. Xcode Command Line Tools (git, compilers)
#   2. Nix (official multi-user installer)
#   3. Clone this repository
#   4. First nix-darwin switch: macOS settings, Homebrew apps, Mac App Store apps,
#      CLI tools and dotfiles (home-manager)
#
# Environment overrides:
#   DOTFILES_REPO  git URL to clone     (default: https://github.com/lxup/dotfiles.git)
#   DOTFILES_DIR   where to clone it    (default: ~/dotfiles)
#   DARWIN_HOST    flake configuration  (default: mac)

set -euo pipefail

DOTFILES_REPO="${DOTFILES_REPO:-https://github.com/lxup/dotfiles.git}"
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
DARWIN_HOST="${DARWIN_HOST:-mac}"
NIX_BIN="/nix/var/nix/profiles/default/bin/nix"

bold=$'\033[1m'; green=$'\033[32m'; yellow=$'\033[33m'; red=$'\033[31m'; reset=$'\033[0m'
step() { printf '\n%s==> %s%s\n' "$bold" "$1" "$reset"; }
ok()   { printf '%s  ✓ %s%s\n' "$green" "$1" "$reset"; }
warn() { printf '%s  ! %s%s\n' "$yellow" "$1" "$reset"; }
die()  { printf '%s  ✗ %s%s\n' "$red" "$1" "$reset" >&2; exit 1; }
confirm() {
  local answer
  read -r -p "  $1 [y/N] " answer </dev/tty
  [[ "$answer" =~ ^[Yy]$ ]]
}

# --- Preflight ---------------------------------------------------------------

step "Preflight"
[[ "$(uname -s)" == "Darwin" ]] || die "This script is for macOS. On Linux use: home-manager switch --flake <repo>#<user>@linux"
[[ "$(uname -m)" == "arm64" ]] || die "The '$DARWIN_HOST' configuration targets Apple silicon (arm64)."
[[ "$EUID" -ne 0 ]] || die "Run this script as your normal user, not with sudo (it asks for sudo when needed)."
ok "macOS on Apple silicon, user '$USER'"

warn "Mac App Store apps are installed during the switch: sign in to the App Store first."
confirm "Signed in to the App Store and ready to continue?" || die "Aborted."

# Keep sudo alive for the whole run.
sudo -v
while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done 2>/dev/null &

# --- 1. Xcode Command Line Tools ---------------------------------------------

step "1/4 Xcode Command Line Tools"
if xcode-select -p >/dev/null 2>&1; then
  ok "Already installed"
else
  xcode-select --install || true
  warn "Finish the installation in the dialog that just opened. Waiting…"
  until xcode-select -p >/dev/null 2>&1; do sleep 5; done
  ok "Installed"
fi

# --- 2. Nix ------------------------------------------------------------------

step "2/4 Nix"
if [[ -x "$NIX_BIN" ]]; then
  ok "Already installed"
else
  sh <(curl -fsSL https://nixos.org/nix/install) --daemon --yes
  ok "Installed"
fi
# Load Nix into this shell (a new terminal does it automatically).
if [[ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
  set +u
  # shellcheck disable=SC1091
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
  set -u
fi

# --- 3. Clone ----------------------------------------------------------------

step "3/4 Dotfiles repository"
if [[ -d "$DOTFILES_DIR/.git" ]]; then
  ok "Already cloned at $DOTFILES_DIR"
else
  git clone "$DOTFILES_REPO" "$DOTFILES_DIR"
  ok "Cloned to $DOTFILES_DIR"
fi

# The flake hardcodes one account name: make sure it matches this user.
flake_user="$(sed -n 's/^[[:space:]]*username = "\(.*\)";.*/\1/p' "$DOTFILES_DIR/flake.nix" | head -1)"
if [[ -n "$flake_user" && "$flake_user" != "$USER" ]]; then
  die "flake.nix sets username = \"$flake_user\" but you are '$USER'. Edit flake.nix, then re-run."
fi

# --- 4. nix-darwin -----------------------------------------------------------

step "4/4 nix-darwin switch (settings, apps, CLI tools, dotfiles)"

if command -v darwin-rebuild >/dev/null 2>&1; then
  ok "nix-darwin already installed, switching"
  sudo darwin-rebuild switch --flake "$DOTFILES_DIR#$DARWIN_HOST"
else
  # nix-darwin refuses to overwrite /etc files it does not recognise, such as the
  # ones the Nix installer edits. Move them aside, and put them back on failure.
  moved=()
  restore_etc() {
    # ${arr[@]+...}: empty arrays are "unbound" under set -u in macOS's bash 3.2.
    for f in ${moved[@]+"${moved[@]}"}; do sudo mv "$f.before-nix-darwin" "$f"; done
  }
  for f in /etc/nix/nix.conf /etc/bashrc /etc/zshrc; do
    if [[ -f "$f" && ! -L "$f" && ! -e "$f.before-nix-darwin" ]]; then
      sudo mv "$f" "$f.before-nix-darwin"
      moved+=("$f")
    fi
  done

  warn "First switch: this downloads every app (Xcode alone is ~15 GB) and can take a while."
  if ! sudo "$NIX_BIN" --extra-experimental-features 'nix-command flakes' \
      run nix-darwin/master#darwin-rebuild -- switch --flake "$DOTFILES_DIR#$DARWIN_HOST"; then
    restore_etc
    die "nix-darwin switch failed (the /etc files were restored). Fix the error above and re-run."
  fi
fi
ok "System configured"

# --- Done --------------------------------------------------------------------

step "Done"
cat <<EOF
  Next:
    • Log out and back in (keyboard layouts and trackpad gestures apply on login).
    • Open a new terminal.
    • Finish the manual steps listed in the README ("After install").

  From now on, after editing the config:
    sudo darwin-rebuild switch --flake $DOTFILES_DIR#$DARWIN_HOST
EOF
