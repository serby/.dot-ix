# macOS-only interactive settings.

# Open the current directory (or a path) in Finder; cd to the front Finder window.
alias o='open'
alias ofd='open .'
cdf() {
  local dir
  dir=$(osascript -e 'tell application "Finder" to if (count of Finder windows) > 0 then get POSIX path of (target of front Finder window as text)') &&
    [[ -n "$dir" ]] && builtin cd -- "$dir"
}

# Flush the DNS cache.
alias flushdns='sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder'

[[ -x /Applications/VLC.app/Contents/MacOS/VLC ]] && alias vlc='/Applications/VLC.app/Contents/MacOS/VLC'
