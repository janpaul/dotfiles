source $DOTFILES/zshrc.common.sh

export SYSTEMD_EDITOR=nvim

alias diff="delta"
alias cd="z"
alias mnts='findmnt --real -o TARGET,SOURCE,FSTYPE,SIZE,USE%'

export CCACHE_DIR=~/.ccache
path=(/usr/lib/ccache $DOTFILES/bin.linux $path)

source $DOTFILES/zshrc.post.sh