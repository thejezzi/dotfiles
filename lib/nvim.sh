# Neovim is always built from source (tag NVIM_REF, default "stable") into ~/.local.
# The built commit is stamped, so reruns are no-ops and --upgrade only rebuilds for a new commit.
NVIM_REPO="https://github.com/neovim/neovim.git"

install_neovim() {
  local upgrade="${1:-0}" ref="${NVIM_REF:-stable}"
  local prefix="${NVIM_PREFIX:-$HOME/.local}" src="$HOME/.local/src/neovim"
  local stamp="$HOME/.local/state/dotfiles/neovim.rev" have want

  have="$(cat "$stamp" 2>/dev/null || true)"
  if [[ -n "$have" && -x "$prefix/bin/nvim" && "$upgrade" != 1 ]]; then
    log_info "neovim already built ($ref)"
    return 0
  fi

  want="$(git ls-remote "$NVIM_REPO" "refs/tags/$ref" "refs/tags/$ref^{}" | awk 'END{print $1}')"
  if [[ -z "$want" ]]; then
    log_error "Could not resolve neovim ref: $ref"
    return 1
  fi
  if [[ "$have" == "$want" && -x "$prefix/bin/nvim" ]]; then
    log_info "neovim $ref up to date"
    return 0
  fi

  if is_dry_run; then
    log_info "[dry-run] would build neovim $ref (${want:0:10}) from source into $prefix"
    return 0
  fi
  log_info "Building neovim ($ref) into $prefix"
  rm -rf "$src"
  mkdir -p "$(dirname "$src")"
  git clone --depth 1 --branch "$ref" "$NVIM_REPO" "$src" || return 1
  make -C "$src" CMAKE_BUILD_TYPE=Release CMAKE_INSTALL_PREFIX="$prefix" || return 1
  make -C "$src" CMAKE_INSTALL_PREFIX="$prefix" install || return 1
  mkdir -p "$(dirname "$stamp")"
  printf '%s\n' "$want" >"$stamp"
  log_success "neovim $ref installed"
}
