# mac-bootstrap shell integration

if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

if command -v fnm >/dev/null 2>&1; then
  eval "$(fnm env --use-on-cd --shell zsh)"
fi

if [[ -d "${HOMEBREW_PREFIX:-/opt/homebrew}/opt/openjdk@21" ]]; then
  export JAVA_HOME="${HOMEBREW_PREFIX:-/opt/homebrew}/opt/openjdk@21"
  export PATH="${JAVA_HOME}/bin:${PATH}"
fi

if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh)
fi

MB_SHELL_DIR="${${(%):-%N}:A:h}"
source "${MB_SHELL_DIR}/aliases.zsh"

local_config="${HOME}/.config/mac-bootstrap/local.zsh"
[[ -f "${local_config}" ]] && source "${local_config}"
unset local_config
unset MB_SHELL_DIR
