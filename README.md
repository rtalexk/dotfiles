# Dotfiles

WIP for the eternal quest of dotfiles management.

Setup script is also WIP

![NeoVim](/assets/neovim.png)

## Setup

`./setup` installs the packages and links every config with stow, on macOS
(Homebrew) and on Arch-based Linux (pacman, with yay for the AUR). It backs up
what would block stow to `*.pre-dotfiles.bak`.

```bash
git clone --recurse-submodules git@github.com:rtalexk/dotfiles.git
cd dotfiles && ./setup
```

Linux notes:

- The login shell is changed to zsh at the end, which asks for the password.
- Ghostty reads `terminal/.config/ghostty/linux.conf` through `platform.conf`, a
  link `setup` creates. It takes the colors of the current Omarchy theme.
- `hypr/.config/hypr/{input,bindings}.lua` are stowed on Linux only: CapsLock as Escape,
  natural scrolling, the three-finger workspace swipe and Alt+Ctrl+Shift+4 for a
  region screenshot to the clipboard. Do not combine
  `caps:escape` with `omarchy:shift_caps_compose`, which rebinds the same key and
  wins. Hyprland reloads the file on save.
- `omarchy/.config/omarchy/` is stowed on Linux only: `shell.json` (bar layout, idle,
  dock) and the `art.cpu` bar plugin that shows the CPU usage. Omarchy writes
  `shell.json` through the link, so `omarchy bar put` and friends edit the repo file.

## Manual macOS setup

Not managed by `setup`, these have to be redone by hand on a new machine.

- **Keyboard → Key repeat rate**: all the way to `Fast`
- **Keyboard → Delay until repeat**: all the way to `Short`
- **Keyboard → Keyboard Shortcuts → Modifier Keys → Caps Lock key**: `Escape`
- **`DOTFILES_PRIVATE_REPO`**: the clone URL of a private sibling repository
  holding the configuration that cannot be public. It is in no repository, so it
  is the one value that has to be looked up again. Set it in
  `shell/.config/shell/machine` (see `shell/.config/shell/machine.example`), which
  `setup` creates on its first run, so pass it on that run:
  `DOTFILES_PRIVATE_REPO=... ./setup`

One keyboard setting has no UI. Holding a key opens the accent picker instead of
repeating until it is off:

```bash
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
```

```bash
defaults write com.apple.finder QLInlinePreviewMinimumSupportedSize -int 514
killall Finder
```

Cmd+M (minimize) is disabled the same way the UI does it, under **Keyboard →
Keyboard Shortcuts → Windows → General → Minimize**. Log out for it to take
effect.

```bash
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 233 \
  '<dict><key>enabled</key><false/><key>value</key><dict><key>parameters</key><array><integer>109</integer><integer>46</integer><integer>1048576</integer></array><key>type</key><string>standard</string></dict></dict>'
```

Cmd+H (hide) has no such toggle, so it is rebound to Cmd+Opt+Ctrl+Shift+H. The
Hide menu item carries the app's name, so each app needs its own entry and an
app installed later keeps Cmd+H until it is added. Restart running apps for it
to take effect.

```bash
for d in /Applications /Applications/Utilities /System/Applications /System/Applications/Utilities "$HOME/Applications"; do
  ls "$d" 2>/dev/null | sed -n 's/\.app$//p'
done | sort -u | while read -r name; do
  defaults write -g NSUserKeyEquivalents -dict-add "Hide $name" '@~^$h'
done
```
