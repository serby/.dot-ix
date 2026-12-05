# Terminal integration: titles, iTerm2 and VS Code shell integration.

# Window/tab title: the directory at the prompt, the command while it runs, with the
# host in front over SSH. Inside tmux this sets the pane title instead.
_dotix_title_host=${SSH_CONNECTION:+"%m: "}
_dotix_title_precmd() { print -Pn -- "\e]0;${_dotix_title_host}%~\a"; }
_dotix_title_preexec() { print -Pn -- "\e]0;${_dotix_title_host}"; print -rn -- "${1[(w)1]:t}"; print -n -- "\a"; }
if [[ -t 1 && "$TERM" != (dumb|linux) ]]; then
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd _dotix_title_precmd
  add-zsh-hook preexec _dotix_title_preexec
fi

if [[ "$TERM_PROGRAM" == iTerm.app && -t 1 && -z "$TMUX" ]]; then
  # Tab colour keyed off the tab index (ITERM_SESSION_ID is "w0t3p1:UUID" -> 3), so
  # neighbouring tabs are easy to tell apart.
  if [[ -n "$ITERM_SESSION_ID" ]]; then
    _dotix_tab="${${ITERM_SESSION_ID#*t}%%p*}"
    case $(( _dotix_tab % 7 )) in
      0) _dotix_rgb=(255 0 0) ;;     # red
      1) _dotix_rgb=(255 102 0) ;;   # orange
      2) _dotix_rgb=(255 204 0) ;;   # yellow
      3) _dotix_rgb=(0 204 0) ;;     # green
      4) _dotix_rgb=(0 153 255) ;;   # blue
      5) _dotix_rgb=(102 0 204) ;;   # indigo
      6) _dotix_rgb=(204 0 204) ;;   # violet
    esac
    print -n "\e]6;1;bg;red;brightness;${_dotix_rgb[1]}\a\e]6;1;bg;green;brightness;${_dotix_rgb[2]}\a\e]6;1;bg;blue;brightness;${_dotix_rgb[3]}\a"
    unset _dotix_tab _dotix_rgb
  fi
  # Marks, command status and triggers.
  [[ -r "$HOME/.iterm2_shell_integration.zsh" ]] && source "$HOME/.iterm2_shell_integration.zsh"
fi

# VS Code terminal: its shell integration (command decorations, sticky scroll). The path
# lookup starts Electron, so it is cached until `code` changes.
if [[ "$TERM_PROGRAM" == vscode ]] && (( $+commands[code] && ! $+functions[__vsc_precmd] )); then
  _dotix_vscode_init() { print -r -- "source ${(q)$(code --locate-shell-integration-path zsh)}"; }
  _dotix_vscode_cache="$XDG_CACHE_HOME/dot-ix/init/vscode-integration.zsh"
  if [[ ! -s "$_dotix_vscode_cache" || "${commands[code]:A}" -nt "$_dotix_vscode_cache" ]]; then
    mkdir -p "${_dotix_vscode_cache:h}"
    _dotix_vscode_init >| "$_dotix_vscode_cache.$$" 2>/dev/null && command mv -f "$_dotix_vscode_cache.$$" "$_dotix_vscode_cache"
  fi
  source "$_dotix_vscode_cache" 2>/dev/null
  unset _dotix_vscode_cache
  unfunction _dotix_vscode_init
fi
