# PATH opnieuw bovenaan zetten (macOS' path_helper heeft hem net omgegooid)
source $DOTFILES/zsh/path.zsh

alias ls='lsd'
alias l='lsd -l'
alias la='lsd -a'
alias lla='lsd -la'
alias lt='lsd --tree'
alias du="dust"
alias cat="bat"
alias diff="delta"

#
# History
HISTFILE=~/.zsh_history HISTSIZE=50000 SAVEHIST=50000
setopt share_history hist_ignore_all_dups hist_ignore_space extended_history

#
# Completely block all autocorrect
unsetopt correct_all correct

#
# Neovim
alias vi="nvim"
alias vim="nvim"
alias neofetch="fastfetch"

#
# Useful functions
alias ,w='curl http://wttr.in/Amsterdam'
alias ,ip='curl -4 -s https://icanhazip.com'
alias ,ip6='curl -6 -s https://icanhazip.com'

#
# Completion (na alle fpath-wijzigingen). -C slaat de check over:
# nieuwe completions? rm ~/.zcompdump*
autoload -Uz compinit
compinit -C

#
# Interactive tools
eval "$(zoxide init zsh)"
eval "$(pay-respects zsh --alias)"

# Local overrides
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local