# Key bindings: emacs style, with the usual terminal keys mapped on macOS and Linux.

bindkey -e

# _dotix_bind WIDGET KEY...: bind every escape sequence a terminal might send.
_dotix_bind() {
  local widget="$1" key; shift
  for key in "$@"; do [[ -n "$key" ]] && bindkey -- "$key" "$widget"; done
}

zmodload zsh/terminfo 2>/dev/null

_dotix_bind beginning-of-line   '^[[H' '^[OH' '^[[1~' "${terminfo[khome]}"
_dotix_bind end-of-line         '^[[F' '^[OF' '^[[4~' "${terminfo[kend]}"
_dotix_bind delete-char         '^[[3~' "${terminfo[kdch1]}"
_dotix_bind backward-word       '^[[1;3D' '^[[1;5D' '^[^[[D' '^[b'
_dotix_bind forward-word        '^[[1;3C' '^[[1;5C' '^[^[[C' '^[f'
_dotix_bind backward-kill-word  '^[^?'
_dotix_bind reverse-menu-complete '^[[Z' "${terminfo[kcbt]}"

# Up/Down search history for what is already typed (substring match when the plugin
# is installed, prefix match otherwise).
if (( $+functions[history-substring-search-up] )); then
  _dotix_bind history-substring-search-up   '^[[A' '^[OA' "${terminfo[kcuu1]}" '^P'
  _dotix_bind history-substring-search-down '^[[B' '^[OB' "${terminfo[kcud1]}" '^N'
else
  autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
  zle -N up-line-or-beginning-search
  zle -N down-line-or-beginning-search
  _dotix_bind up-line-or-beginning-search   '^[[A' '^[OA' "${terminfo[kcuu1]}" '^P'
  _dotix_bind down-line-or-beginning-search '^[[B' '^[OB' "${terminfo[kcud1]}" '^N'
fi

# Ctrl-X Ctrl-E: edit the command line in $EDITOR.
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# Ctrl-Space accepts the autosuggestion; Right-arrow and End still do too.
(( $+widgets[autosuggest-accept] )) && bindkey '^ ' autosuggest-accept

# Alt-. inserts the last word of the previous command (emacs default, made explicit).
bindkey '^[.' insert-last-word

# Ctrl-Z on an empty line brings the last background job back to the foreground.
_dotix_fg() {
  if [[ -z "$BUFFER" ]] && (( ${#jobstates} )); then
    BUFFER=fg
    zle accept-line
  else
    zle push-input
  fi
}
zle -N _dotix_fg
bindkey '^Z' _dotix_fg

unfunction _dotix_bind
