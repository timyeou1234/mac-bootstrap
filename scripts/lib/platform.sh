#!/usr/bin/env bash

detect_platform() {
  case "$(uname -m)" in
    arm64)
      MB_ARCH=arm64
      MB_BREW_PREFIX=/opt/homebrew
      ;;
    x86_64)
      MB_ARCH=x86_64
      MB_BREW_PREFIX=/usr/local
      ;;
    *)
      error "Unsupported architecture: $(uname -m)"
      return 1
      ;;
  esac
  export MB_ARCH MB_BREW_PREFIX
}

require_macos() {
  if [[ "$(uname -s)" != "Darwin" ]]; then
    error "mac-bootstrap supports macOS only."
    return 1
  fi
}

refresh_brew_environment() {
  if [[ -x "${MB_BREW_PREFIX}/bin/brew" ]]; then
    eval "$("${MB_BREW_PREFIX}/bin/brew" shellenv)"
  fi
}
