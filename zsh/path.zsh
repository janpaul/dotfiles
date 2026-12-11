# PATH-volgorde. Gesourced in .zshenv (voor scripts) én .zshrc
# (om na macOS' path_helper weer bovenaan te staan).
# Laatst toegevoegd = eerst in PATH. typeset -U ontdubbelt.

[[ -n ${HOMEBREW_PREFIX:-} ]] && path=($HOMEBREW_PREFIX/bin $HOMEBREW_PREFIX/sbin $HOMEBREW_PREFIX/opt/curl/bin $path)
[[ -d /opt/workbrew/bin ]]    && path=(/opt/workbrew/bin $path)
[[ -d $HOME/.cargo/bin ]]     && path=($HOME/.cargo/bin $path)

case $OSTYPE in
  darwin*) path=($DOTFILES/bin.macos $path) ;;
  linux*)  path=(/usr/lib/ccache $DOTFILES/bin.linux $path) ;;
esac

path=($HOME/.local/bin $path)