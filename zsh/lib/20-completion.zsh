# Completion.

fpath=(
  "$DOTIX_LOCAL/functions"
  "$_dotix_plugins/zsh-completions/src"
  ${HOMEBREW_PREFIX:+"$HOMEBREW_PREFIX/share/zsh/site-functions"}
  $fpath
)
fpath=(${^fpath}(N-/))

# Rebuild the dump at most once a day; otherwise trust it (-C) for a fast start.
# -i skips insecure directories silently instead of prompting (which would hang
# non-interactive callers such as IDE and agent shells).
_dotix_zcompdump="$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION"
[[ -d "${_dotix_zcompdump:h}" ]] || mkdir -p "${_dotix_zcompdump:h}"
autoload -Uz compinit
if [[ -n ${_dotix_zcompdump}(#qN.mh-24) ]]; then
  compinit -C -i -d "$_dotix_zcompdump"
else
  compinit -i -d "$_dotix_zcompdump"
  # compinit only rewrites the dump when the function list changes; mark it fresh so the
  # next day's shells take the fast path, and compile it for a faster load.
  touch "$_dotix_zcompdump"
  { [[ "$_dotix_zcompdump" -nt "$_dotix_zcompdump.zwc" ]] && zcompile -U "$_dotix_zcompdump" } &!
fi
unset _dotix_zcompdump

zmodload zsh/complist
setopt COMPLETE_IN_WORD ALWAYS_TO_END AUTO_MENU AUTO_PARAM_SLASH
unsetopt MENU_COMPLETE

zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME/zsh/zcompcache"
# Case-insensitive, then partial-word (f-b -> foo-bar), then substring matching.
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' menu select
zstyle ':completion:*' group-name ''
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*:warnings' format 'no matches for: %d'
zstyle ':completion:*' squeeze-slashes yes
zstyle ':completion:*:*:cd:*' tag-order local-directories directory-stack path-directories
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#) ([0-9a-z-]#)*=01;34=0=01'
zstyle ':completion:*:*:*:*:processes' command 'ps -u $LOGNAME -o pid,user,command -w'
