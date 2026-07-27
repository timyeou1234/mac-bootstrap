alias ll='ls -lah'
alias la='ls -A'
alias c='clear'
alias ..='cd ..'
alias ...='cd ../..'
alias g='git'
alias gst='git status --short --branch'
alias gl='git log --oneline --decorate --graph --all'
alias dc='docker compose'
alias pn='pnpm'

mkcd() {
  mkdir -p "$1" && cd "$1"
}
