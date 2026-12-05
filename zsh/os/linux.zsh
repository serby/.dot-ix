# Linux-only interactive settings: make the macOS habits work here too.

# open, pbcopy and pbpaste, backed by xdg-open and ~/.dot-ix/bin/clip (Wayland, X11,
# or OSC 52 to the local terminal over SSH and tmux).
(( $+commands[open] )) || { (( $+commands[xdg-open] )) && alias open='xdg-open'; }
(( $+commands[pbcopy] )) || alias pbcopy='clip'
(( $+commands[pbpaste] )) || alias pbpaste='clip --paste'

# GNU ls colours for completion lists when dircolors is available.
if [[ -z "$LS_COLORS" ]] && (( $+commands[dircolors] )); then
  eval "$(dircolors -b)"
  zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
fi
