source $DOTFILES/zshrc.common.sh

alias cd="z"
alias mnts='findmnt --real -o TARGET,SOURCE,FSTYPE,SIZE,USE%'

source $DOTFILES/zshrc.post.sh