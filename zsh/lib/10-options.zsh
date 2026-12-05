# Shell options and history.

# History lives in the XDG state directory rather than $HOME (which can carry ACLs
# that stop zsh managing its lock file there).
[[ -d "$XDG_STATE_HOME/zsh" ]] || mkdir -p -m 700 "$XDG_STATE_HOME/zsh"
HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=100000
SAVEHIST=100000

# Per-terminal history: each session's own commands come first on up-arrow, then the
# shared file as it was at startup. Commands are written to the file immediately, so
# new shells see everything. Run `fc -RI` to pull in other terminals' new commands.
setopt EXTENDED_HISTORY INC_APPEND_HISTORY
unsetopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS HIST_FIND_NO_DUPS
setopt HIST_EXPIRE_DUPS_FIRST HIST_VERIFY

# Directories: type a path to cd to it; `cd -<TAB>` / `d` list the stack.
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT PUSHD_TO_HOME

# Globbing and input.
setopt EXTENDED_GLOB INTERACTIVE_COMMENTS NO_BEEP
unsetopt CORRECT CORRECT_ALL FLOW_CONTROL

# Jobs.
setopt LONG_LIST_JOBS NOTIFY
unsetopt BG_NICE

# Alt-Backspace and Alt-arrows stop at / . - _ = so paths edit one component at a time.
WORDCHARS='*?[]~&;!#$%^(){}<>'

# More file descriptors for parallel builds and test runs (macOS defaults to 256).
(( $(ulimit -n) < 4096 )) && ulimit -n 4096 2>/dev/null
