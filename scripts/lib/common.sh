#!/usr/bin/env bash

if [[ -n "${MB_COMMON_LOADED:-}" ]]; then
  return 0
fi
MB_COMMON_LOADED=1

COLOR_RESET=''
COLOR_RED=''
COLOR_GREEN=''
COLOR_YELLOW=''
COLOR_BLUE=''

if [[ -t 1 && "${NO_COLOR:-}" == "" ]]; then
  COLOR_RESET=$'\033[0m'
  COLOR_RED=$'\033[31m'
  COLOR_GREEN=$'\033[32m'
  COLOR_YELLOW=$'\033[33m'
  COLOR_BLUE=$'\033[34m'
fi

heading() { printf '\n%s==> %s%s\n' "${COLOR_BLUE}" "$*" "${COLOR_RESET}"; }
info() { printf '%sINFO%s  %s\n' "${COLOR_BLUE}" "${COLOR_RESET}" "$*"; }
warn() { printf '%sWARN%s  %s\n' "${COLOR_YELLOW}" "${COLOR_RESET}" "$*" >&2; }
error() { printf '%sERROR%s %s\n' "${COLOR_RED}" "${COLOR_RESET}" "$*" >&2; }
success() { printf '%sPASS%s  %s\n' "${COLOR_GREEN}" "${COLOR_RESET}" "$*"; }

is_dry_run() { [[ "${MB_DRY_RUN:-0}" == "1" ]]; }
command_exists() { command -v "$1" >/dev/null 2>&1; }

quote_command() {
  local arg
  for arg in "$@"; do
    printf '%q ' "${arg}"
  done
  printf '\n'
}

run() {
  if is_dry_run; then
    printf 'DRY   '
    quote_command "$@"
    return 0
  fi
  "$@"
}

confirm() {
  local prompt="$1"
  if [[ "${MB_NON_INTERACTIVE:-0}" == "1" ]]; then
    return 0
  fi
  printf '%s [y/N] ' "${prompt}"
  local reply
  read -r reply
  [[ "${reply}" == "y" || "${reply}" == "Y" ]]
}

ensure_directory() {
  local directory="$1"
  [[ -d "${directory}" ]] || run mkdir -p "${directory}"
}

ensure_line() {
  local line="$1"
  local file="$2"
  if [[ -f "${file}" ]] && grep -Fqx "${line}" "${file}"; then
    info "Already configured: ${file}"
    return 0
  fi
  if is_dry_run; then
    printf 'DRY   append %q to %q\n' "${line}" "${file}"
    return 0
  fi
  ensure_directory "$(dirname "${file}")"
  touch "${file}"
  printf '\n%s\n' "${line}" >>"${file}"
}
