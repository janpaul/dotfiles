# Dotfiles 

This is my personal unix/shell/command line configuration.

You can look, but you can't touch ;-)

## Installation

### Clone this repository:

```sh
mkdir -p ~/code
git clone git@github.com:janpaul/dotfiles.git ~/code/dotfiles
```

### Symlink the configuration:

Don't do this as root or under sudo. This replaces existing files, so back up anything you want to keep. If
`~/.config/nvim` already exists as a real directory, move it away first, otherwise the link ends up inside it.

```sh
export DOTFILES=~/code/dotfiles
mkdir -p ~/.config ~/.claude

ln -sfn "$DOTFILES/ignore" ~/.ignore
ln -sfn "$DOTFILES/gitconfig" ~/.gitconfig
ln -sfn "$DOTFILES/gitignore" ~/.gitignore
ln -sfn "$DOTFILES/zsh/zshenv" ~/.zshenv
ln -sfn "$DOTFILES/npmrc" ~/.npmrc
ln -sfn "$DOTFILES/ghci" ~/.ghci
ln -sfn "$DOTFILES/nvim" ~/.config/nvim
ln -sfn "$DOTFILES/starship.toml" ~/.config/starship.toml
ln -sfn "$DOTFILES/claude/CLAUDE.md" ~/.claude/CLAUDE.md
```

The `.zshrc` depends on the OS. On macOS:

```sh
ln -sfn "$DOTFILES/zshrc.macos.sh" ~/.zshrc
```

On Linux:

```sh
ln -sfn "$DOTFILES/zshrc.linux.sh" ~/.zshrc
```

Machine-specific git settings go in `~/.gitconfig.local`, which is not in this repository:

```sh
touch ~/.gitconfig.local
```

### Set the macOS defaults (macOS only):

```sh
defaults write -g ApplePressAndHoldEnabled -bool true
defaults write com.apple.Dock autohide-delay -float 0
defaults write com.apple.finder QLEnableTextSelection -bool true
defaults write com.apple.finder AppleShowAllFiles -bool true
chflags nohidden ~/Library/
```

Log out and back in to apply them all.

### Install Homebrew:

Skip this if `brew` is already there. Otherwise, follow the instructions on [brew.sh](https://brew.sh/). Skip the
"Next steps" the installer prints at the end: `~/.zshenv` already loads Homebrew, so don't add `brew shellenv` to
`~/.zprofile`.

### Install all homebrew packages:

The [Brewfile](Brewfile) works on every OS:

```sh
brew bundle --file="$DOTFILES/Brewfile"
```

On macOS, also install the apps and fonts from [Brewfile.macos](Brewfile.macos):

```sh
brew bundle --file="$DOTFILES/Brewfile.macos"
```

### Use Homebrew's zsh as login shell (macOS only):

```sh
grep -qx "$HOMEBREW_PREFIX/bin/zsh" /etc/shells || echo "$HOMEBREW_PREFIX/bin/zsh" | sudo tee -a /etc/shells
chsh -s "$HOMEBREW_PREFIX/bin/zsh"
```

### Install Rust:

Skip the first two lines if `rustup` is already there.

```sh
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
source ~/.cargo/env
cargo install pay-respects cargo-update
```

Open a new terminal and you're done.

## Update:

Once in a while, run:

```sh
,update.sh (in the dotfiles/bin directory)
```

This will update, well, everything.

## Rejoice
