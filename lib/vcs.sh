# git_sync URL DIR [UPGRADE=0]
# Clones when DIR is missing. An existing clone is only touched with UPGRADE=1, and only when clean.
git_sync() {
  local url="$1" dir="$2" upgrade="${3:-0}"

  if [[ -d "$dir/.git" ]]; then
    [[ "$upgrade" == 1 ]] || return 0
    if [[ -n "$(git -C "$dir" status --porcelain 2>/dev/null)" ]]; then
      log_warn "Local changes, not updating: $dir"
      return 0
    fi
    if is_dry_run; then
      log_info "[dry-run] would update $dir"
      return 0
    fi
    if git -C "$dir" pull --ff-only --quiet; then
      log_info "Updated $(basename "$dir")"
    else
      log_warn "Could not update $dir"
    fi
    return 0
  fi

  if [[ -e "$dir" ]]; then
    log_error "$dir exists but is not a git repository"
    return 1
  fi
  if is_dry_run; then
    log_info "[dry-run] would clone $url -> $dir"
    return 0
  fi

  mkdir -p "$(dirname "$dir")"
  git clone --depth 1 --quiet "$url" "$dir" && log_success "Cloned $(basename "$dir")"
}
