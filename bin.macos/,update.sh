#!/opt/homebrew/bin/zsh

#
# Update homebrew and cleanup
brew update && brew upgrade --greedy && brew cleanup --prune=all && brew autoremove

#
# Refresh tldr docs
command -v tldr &>/dev/null && tldr --update

#
# From here: personal laptop specific stuff
require_host SaintVitusDance

# Update rust shizzle
command -v rustup &>/dev/null && rustup update
if command -v cargo-install-update &>/dev/null; then
  cargo install-update -a
fi
