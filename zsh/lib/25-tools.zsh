# Tool integrations. Each is skipped when the tool is not installed.

# mise: auto-switch tool versions on cd. The shims on PATH (zshenv) already cover
# non-interactive shells; this adds per-directory switching at the prompt.
_dotix_cache_eval mise mise activate zsh

# fzf: Ctrl-R history, Ctrl-T files, Alt-C cd. Needs fzf 0.48+ for `fzf --zsh`.
if (( $+commands[fzf] )); then
  if (( $+commands[fd] )); then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
  fi
  export FZF_DEFAULT_OPTS='--height=40% --layout=reverse --border=rounded --info=inline-right --cycle'
  (( $+commands[bat] )) && export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {} 2>/dev/null'"
  (( $+commands[eza] )) && export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always {} | head -100'"
  # Key bindings need the line editor; skip them in `zsh -i -c` (IDE and agent shells).
  [[ -o zle && -t 0 ]] && _dotix_cache_eval fzf fzf --zsh
fi

# zoxide: `z foo` jumps to the most used directory matching foo, `zi` picks with fzf.
_dotix_cache_eval zoxide zoxide init zsh

# direnv: per-directory .envrc files.
_dotix_cache_eval direnv direnv hook zsh

# Bun completions.
[[ -s "$HOME/.bun/_bun" ]] && source "$HOME/.bun/_bun"

# bat theme follows the terminal background on bat 0.25+.
export BAT_STYLE='numbers,changes,header'
