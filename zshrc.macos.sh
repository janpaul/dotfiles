source $DOTFILES/zshrc.common.sh

# macOS-specific overrides and additions
alias diff="git-delta"

path=($DOTFILES/bin.macos $HOME/.local/bin $path)

# Java via IntelliJ's ingebouwde JBR
jbr="/Applications/IntelliJ IDEA.app/Contents/jbr/Contents/Home"
if [[ -d $jbr ]]; then
  export JAVA_HOME=$jbr
  path=($JAVA_HOME/bin $path)
fi
unset jbr

[[ -d $HOME/code/vcpkg ]] && export VCPKG_ROOT=$HOME/code/vcpkg

source $DOTFILES/zshrc.post.sh