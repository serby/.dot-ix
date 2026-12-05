# Small interactive helpers. Bigger tools live in ~/.dot-ix/bin.

# mkcd DIR: make a directory and cd into it.
mkcd() { mkdir -p -- "$1" && builtin cd -- "$1"; }

# up [N]: go up N directories (default 1).
up() { local n=${1:-1} p=; while (( n-- > 0 )); do p+=../; done; builtin cd -- "${p:-.}"; }

# imageinfo FILE...: dimensions, colours and bit depth (GraphicsMagick or ImageMagick).
imageinfo() {
  if (( $+commands[gm] )); then
    command gm identify -format "%wx%h %b unique_colors:%k bit_depth:%q - %i\n" "$@"
  else
    magick identify -format "%wx%h %b unique_colors:%k bit_depth:%q - %i\n" "$@"
  fi
}

# rg-edit PATTERN: pick a ripgrep match with fzf and open it in $EDITOR at that line.
rge() {
  local match
  match=$(rg --line-number --no-heading --color=always --smart-case "$@" |
    fzf --ansi --delimiter=: --preview 'bat --color=always --highlight-line {2} {1}' \
        --preview-window='+{2}/2') || return
  local file="${match%%:*}" rest="${match#*:}"
  case "$EDITOR" in
    code*) code --goto "$file:${rest%%:*}" ;;
    *) "$EDITOR" "+${rest%%:*}" "$file" ;;
  esac
}
