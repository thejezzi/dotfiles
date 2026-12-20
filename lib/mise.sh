# Tools live in ~/.config/mise/conf.d/*.toml (stowed from the packages), mise merges them.
ensure_mise() {
  local shims="$HOME/.local/share/mise/shims"
  if ! has_command mise; then
    if [[ -x "$HOME/.local/bin/mise" ]]; then
      export PATH="$HOME/.local/bin:$PATH"
    elif is_dry_run; then
      log_info "[dry-run] would install mise (https://mise.run), then every tool from conf.d"
      return 1
    else
      log_info "Installing mise"
      curl -fsSL https://mise.run | sh || return 1
      export PATH="$HOME/.local/bin:$PATH"
    fi
  fi
  # Shims make the tools mise installs (node, jq, ...) visible to the rest of this run.
  case ":$PATH:" in
  *":$shims:"*) ;;
  *) export PATH="$shims:$PATH" ;;
  esac
}

install_mise_tools() {
  local upgrade="${1:-0}" missing
  if ! ensure_mise; then
    is_dry_run && return 0
    return 1
  fi
  if is_dry_run; then
    # The conf.d files may not be stowed yet, so read them from the repo.
    missing="$(MISE_CONFIG_DIR="$WORKDIR/packages/common/.config/mise" mise ls --missing 2>/dev/null || true)"
    if [[ -n "$missing" ]]; then
      log_info "[dry-run] mise would install:"
      printf '%s\n' "$missing" | awk '{print "    " $1}'
    else
      log_info "mise tools up to date."
    fi
    if [[ "$upgrade" == 1 ]]; then log_info "[dry-run] would run: mise upgrade"; fi
    return 0
  fi
  if [[ "$upgrade" == 1 ]]; then
    mise upgrade || log_warn "mise upgrade reported problems"
  fi
  if [[ -n "$(mise ls --missing 2>/dev/null)" ]]; then
    mise install
  else
    log_info "mise tools up to date."
  fi
}
