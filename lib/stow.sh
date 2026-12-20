# Stow packages for this machine, in link order.
stow_packages() {
  local pkg
  local -a want=(common pi agents)
  is_macos && want+=(macos)
  [[ "$(get_profile)" == work ]] && want+=(work)
  for pkg in "${want[@]}"; do
    [[ -d "${WORKDIR}/packages/${pkg}" ]] && printf '%s\n' "$pkg"
  done
  return 0
}

# migrate_stow_links PACKAGE [FORCE] [CHECK_ONLY]
# Finds what blocks stow: real files and links that point elsewhere. Dangling links are removed.
# FORCE=1 backs the blocking file up as <file>.pre-dotfiles (never over an older backup).
# CHECK_ONLY=1 only reports and changes nothing.
migrate_stow_links() {
  local package="$1" force="${2:-0}" check="${3:-0}"
  local pkg_dir="${WORKDIR}/packages/${package}"
  local src="" rel="" dst="" backup="" removed=0 blocked=0

  if [[ ! -d "$pkg_dir" ]]; then
    log_warn "Package directory missing, skipping migration: $pkg_dir"
    return 0
  fi

  while IFS= read -r -d '' src; do
    rel="${src#"$pkg_dir"/}"
    dst="$HOME/$rel"

    if [[ -L "$dst" && ! -e "$dst" ]]; then
      [[ "$check" == 1 ]] && continue
      log_info "Removing stale symlink: $dst"
      mutate rm "$dst"
      removed=$((removed + 1))
      continue
    fi

    [[ -e "$dst" ]] || continue
    # Already our file, also when reached through an old folded directory link.
    [[ "$(readlink -f "$dst")" == "$(readlink -f "$src")" ]] && continue

    # An identical copy loses nothing, so stow may take its place without --force.
    if [[ ! -L "$dst" ]] && cmp -s "$dst" "$src"; then
      [[ "$check" == 1 ]] && continue
      log_info "Replacing identical copy: $dst"
      mutate rm -f "$dst"
      continue
    fi

    if [[ "$force" != 1 ]]; then
      log_error "Existing file blocks stow: $dst (use --force to replace it)"
      blocked=1
      continue
    fi
    [[ "$check" == 1 ]] && continue
    backup="$dst.pre-dotfiles"
    [[ -e "$backup" || -L "$backup" ]] && backup="$backup.$(date +%Y%m%d%H%M%S)"
    log_warn "Force: replacing $dst (backup: $backup)"
    mutate cp -a "$dst" "$backup" && mutate rm -f "$dst"
  done < <(find "$pkg_dir" \( -type f -o -type l \) -print0)

  if ((removed > 0)); then
    log_success "Migrated $removed stale symlink(s) for package '$package'"
  fi

  ((blocked == 0))
}

# Read-only: does anything block stow? Run this before changing anything else.
check_stow_conflicts() {
  local force="${1:-0}" pkg rc=0
  while IFS= read -r pkg; do
    migrate_stow_links "$pkg" "$force" 1 || rc=1
  done < <(stow_packages)
  return "$rc"
}

apply_dotfiles() {
  local force="${1:-0}" pkg
  local -a pkgs=() mode=(--restow)
  # A dry run uses plain stow in simulation mode, so only real changes are listed.
  is_dry_run && mode=(--simulate --verbose)

  if [[ "$force" == 1 ]]; then
    log_warn "Force mode: blocking files in \$HOME will be replaced (backup: <file>.pre-dotfiles)"
  fi

  while IFS= read -r pkg; do pkgs+=("$pkg"); done < <(stow_packages)

  for pkg in "${pkgs[@]}"; do
    migrate_stow_links "$pkg" "$force" || return 1
  done

  for pkg in "${pkgs[@]}"; do
    log_info "Stowing package: $pkg"
    # --no-folding keeps directories real, so generated files never end up inside the repo.
    stow --dir="${WORKDIR}/packages" --target="$HOME" "${mode[@]}" --no-folding "$pkg" || return 1
  done
}
