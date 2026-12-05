# Aliases. Personal and work shortcuts belong in ~/.config/dot-ix/rc.d/.

# Listing: eza when installed, otherwise coloured ls (BSD and GNU flags differ).
if (( $+commands[eza] )); then
  alias ls='eza --group-directories-first'
  alias l='eza -1 --group-directories-first'
  alias ll='eza -l --git --group-directories-first --time-style=long-iso'
  alias la='eza -la --git --group-directories-first --time-style=long-iso'
  alias lt='eza --tree --level=2 --group-directories-first'
elif [[ "$OSTYPE" == darwin* ]]; then
  export CLICOLOR=1
  alias l='ls -1'
  alias ll='ls -lh'
  alias la='ls -lAh'
else
  alias ls='ls --color=auto --group-directories-first'
  alias l='ls -1'
  alias ll='ls -lh'
  alias la='ls -lAh'
fi

alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias d='dirs -v'
for _dotix_i in {1..9}; do alias "$_dotix_i"="cd -$_dotix_i"; done; unset _dotix_i

alias path='print -rl -- $path'
alias reload='exec zsh'
alias weather='curl -s wttr.in'
alias h='fc -li 1 | grep -i --'

alias g=git
alias t=tm
