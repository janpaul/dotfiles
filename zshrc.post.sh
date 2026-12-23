# fzf keybindings en completion, prompt, node-versie per directory
(( $+commands[fzf] ))      && eval "$(fzf --zsh)"
(( $+commands[starship] )) && eval "$(starship init zsh)"
(( $+commands[fnm] ))      && eval "$(fnm env --use-on-cd --shell zsh)"

# Plugins: eerst brew, anders het pad van de distro
for p in ${HOMEBREW_PREFIX:-/nonexistent}/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
         /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh; do
  [[ -r $p ]] && { source $p; break }
done

# Syntax highlighting als allerlaatste
for p in ${HOMEBREW_PREFIX:-/nonexistent}/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh \
         /usr/share/zsh/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh; do
  [[ -r $p ]] && { source $p; break }
done
unset p