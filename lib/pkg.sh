# Package helpers.
is_pkg_installed() {
  local pkg="$1"
  if is_macos; then
    brew list --versions "$pkg" >/dev/null 2>&1
  elif is_fedora; then
    rpm -q "$pkg" >/dev/null 2>&1
  else
    return 1
  fi
}

ask() {
  local question="$1"
  local answer
  printf "[%s] %s " "$(color "${ANSI_GREEN}" "?")" "$question"
  read -r -p "[y/N] " answer
  case "$answer" in
  y | Y | yes | YES | Yes) return 0 ;;
  *) return 1 ;;
  esac
}

ensure_brew() {
  if ! has_command "brew"; then
    log_warn "You need to have brew on your system for this to work"
    if is_dry_run; then
      log_info "[dry-run] would offer to install Homebrew"
      return 0
    fi
    if ask "Autoinstall brew?"; then
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
  fi
}

# Installs what is missing with the system package manager.
system_install() {
  local -a pm=()
  local -a missing=()
  if is_macos; then
    ensure_brew
    pm=(brew install)
  elif is_fedora; then
    pm=(sudo dnf install ${DOTFILES_ASSUME_YES:+-y})
  else
    log_error "OS not supported"
    return 1
  fi

  for pkg in "$@"; do
    if ! is_pkg_installed "$pkg"; then
      missing+=("$pkg")
    fi
  done

  if ((${#missing[@]} == 0)); then
    log_info "Everything up to date."
    return 0
  fi

  log_info "Installing: ${missing[*]}"
  mutate "${pm[@]}" "${missing[@]}"
  is_dry_run || log_success "Installed all dependencies."
}

# manifest/packages.tsv: command <TAB> fedora-package <TAB> macos-package   ("-" = not needed)
# A package is only installed when its command is missing, then system_install re-checks rpm/brew.
install_manifest_packages() {
  local file="${1:-$WORKDIR/manifest/packages.tsv}" cmd fed mac pkg
  local -a want=()

  while IFS=$'\t' read -r cmd fed mac _; do
    [[ -z "$cmd" || "$cmd" == \#* ]] && continue
    has_command "$cmd" && continue
    if is_macos; then pkg="$mac"; else pkg="$fed"; fi
    [[ -z "$pkg" || "$pkg" == - ]] && continue
    want+=("$pkg")
  done <"$file"

  if ((${#want[@]} == 0)); then
    log_info "System packages up to date."
    return 0
  fi
  system_install "${want[@]}"
}

# macOS-only apps and formulas: Brewfile.macos, plus Brewfile.work for the work profile.
install_brewfile() {
  local f
  local -a files=("$@")
  is_macos || return 0
  if ((${#files[@]} == 0)); then
    files=("$WORKDIR/manifest/Brewfile.macos")
    [[ "$(get_profile)" == work ]] && files+=("$WORKDIR/manifest/Brewfile.work")
  fi
  for f in "${files[@]}"; do
    [[ -r "$f" ]] || continue
    if brew bundle check --file="$f" >/dev/null 2>&1; then
      log_info "$(basename "$f") up to date."
      continue
    fi
    if is_dry_run; then
      log_info "[dry-run] brew bundle would install ($(basename "$f")):"
      brew bundle check --file="$f" --verbose 2>&1 | grep -i 'needs to be installed' | sed 's/^/    /' || true
      continue
    fi
    brew bundle --file="$f"
  done
}
