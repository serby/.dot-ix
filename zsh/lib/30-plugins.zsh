# zsh plugins, cloned into $XDG_DATA_HOME/dot-ix/plugins by install.sh (list in
# zsh/plugins.txt). Order matters: fzf-tab after compinit and before anything that
# wraps widgets; syntax highlighting after that; history-substring-search last.

if (( $+commands[fzf] )) && _dotix_plugin Aloxaf/fzf-tab; then
  zstyle ':completion:*' menu no
  zstyle ':completion:*:descriptions' format '[%d]'
  zstyle ':fzf-tab:*' switch-group '<' '>'
  zstyle ':fzf-tab:*' fzf-flags --height=50% --border=rounded
  if (( $+commands[eza] )); then
    zstyle ':fzf-tab:complete:(cd|z|pushd|eza|ls):*' fzf-preview 'eza -1 --color=always --icons=never $realpath'
  else
    zstyle ':fzf-tab:complete:(cd|z|pushd|ls):*' fzf-preview 'ls -1 $realpath'
  fi
  zstyle ':fzf-tab:complete:git-(add|diff|restore|checkout):*' fzf-preview 'git diff --color=always -- $word | head -200'
fi

ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=40
ZSH_AUTOSUGGEST_MANUAL_REBIND=1
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=244'
_dotix_plugin zsh-users/zsh-autosuggestions zsh-autosuggestions.zsh

ZSH_HIGHLIGHT_MAXLENGTH=512
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets)
_dotix_plugin zsh-users/zsh-syntax-highlighting zsh-syntax-highlighting.zsh

HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=1
HISTORY_SUBSTRING_SEARCH_FUZZY=1
_dotix_plugin zsh-users/zsh-history-substring-search zsh-history-substring-search.zsh
