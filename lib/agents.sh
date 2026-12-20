# pi: the installer from pi.dev, afterwards pi updates itself. The installer asks for confirmation
# on a terminal and takes the default (install) without one, so it runs detached from the terminal.
install_pi() {
  local script
  has_command pi && return 0
  [[ -x "$HOME/.pi/agent/bin/pi" ]] && return 0
  if is_dry_run; then
    log_info "[dry-run] would run the installer from https://pi.dev/install.sh"
    return 0
  fi
  if ! has_command node; then
    log_error "pi needs Node.js 22.19+ (installed by the mise step); run apply.sh again once mise worked"
    return 1
  fi
  log_info "Installing pi"
  script="$(mktemp)"
  curl -fsSL https://pi.dev/install.sh -o "$script" || {
    rm -f "$script"
    return 1
  }
  if has_command setsid; then
    setsid -w sh "$script" </dev/null
  elif has_command python3; then
    python3 -c 'import os,sys; os.setsid(); os.execvp(sys.argv[1], sys.argv[1:])' sh "$script" </dev/null
  else
    sh "$script"
  fi
  local rc=$?
  rm -f "$script"
  return "$rc"
}

# herdr-prefix is a herdr-app mod; its install.sh refuses to run twice, so check first.
install_herdr_prefix() {
  local upgrade="${1:-0}" home="${HERDR_APP_HOME:-$HOME/.config/herdr-app}"
  has_command herdr-app || {
    log_warn "herdr-app not found, skipping herdr-prefix"
    return 0
  }
  [[ -d "$home/mods/prefix" ]] && return 0
  git_sync https://github.com/thejezzi/herdr-prefix.git "$HOME/.local/src/herdr-prefix" "$upgrade" || return 1
  mutate "$HOME/.local/src/herdr-prefix/install.sh"
}

# Tools without a reliable unattended installer: just say what is missing.
report_missing_tools() {
  local cmd
  for cmd in grover claude codex cursor-agent; do
    has_command "$cmd" || log_warn "Not installed (install manually): $cmd"
  done
  if ! is_macos && ! has_command ollama; then
    log_warn "Not installed (install manually): ollama -> https://ollama.com/install.sh"
  fi
  return 0
}
