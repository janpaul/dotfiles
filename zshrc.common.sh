# Geen dubbele entries in PATH en fpath, de eerste wint
typeset -U path PATH fpath FPATH

export LANG=en_GB.UTF-8
export EMAIL=janpaul@elidon.net

alias ls='lsd'
alias l='lsd -l'
alias la='lsd -a'
alias lla='lsd -la'
alias lt='lsd --tree'
alias du="dust"
alias cat="bat"

#
# Homebrew
export HOMEBREW_NO_ENV_HINTS=1
for brew in /opt/workbrew/bin/brew \
            /opt/homebrew/bin/brew \
            /usr/local/bin/brew \
            /home/linuxbrew/.linuxbrew/bin/brew; do
  if [[ -x $brew ]]; then
    eval "$($brew shellenv)"
    break
  fi
done
unset brew

[[ -d /opt/workbrew ]] && path=(/opt/workbrew/bin $path)

if [[ -n ${HOMEBREW_PREFIX:-} ]]; then
  path=($HOMEBREW_PREFIX/opt/curl/bin $path)
  export LDFLAGS="-L$HOMEBREW_PREFIX/opt/libxml2/lib -L$HOMEBREW_PREFIX/opt/curl/lib ${LDFLAGS:-}"
  export CPPFLAGS="-I$HOMEBREW_PREFIX/opt/libxml2/include -I$HOMEBREW_PREFIX/opt/curl/include ${CPPFLAGS:-}"
  fpath=($HOMEBREW_PREFIX/share/zsh-completions $fpath)
fi

#
# History
HISTFILE=~/.zsh_history HISTSIZE=50000 SAVEHIST=50000
setopt share_history hist_ignore_all_dups hist_ignore_space extended_history

#
# Completely block all autocorrect
unsetopt correct_all correct

#
# Bun
export BUN_INSTALL="$HOME/.bun"
[[ -d $BUN_INSTALL ]] && path=($BUN_INSTALL/bin $path)

#
# Neovim
alias vi="nvim"
alias vim="nvim"
alias neofetch="fastfetch"
export EDITOR=nvim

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

# bun completions (na compinit, want die gebruikt compdef)
[[ -s $BUN_INSTALL/_bun ]] && source $BUN_INSTALL/_bun

#
# Interactive stuff
if [[ -o interactive ]]; then
  eval "$(zoxide init zsh)"
  eval "$(pay-respects zsh --alias)"
fi

export PATH

# Local overrides
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local