#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/lib.sh"

usage() {
  cat <<USAGE
Usage: $0 [--dry-run] [--force] [--upgrade] [--yes] [--profile NAME]

  -n, --dry-run    show what would change, change nothing
  -y, --yes        do not ask before installing system packages
  -f, --force      replace real files that block stow (backup: <file>.pre-dotfiles)
  -u, --upgrade    update git clones, mise tools and rebuild neovim when a new commit exists
      --profile    personal (default) or work; stored in ~/.config/dotfiles/profile, not in the repo
USAGE
}

force=0
upgrade=0
profile_arg=""
DRY_RUN=0
while (($#)); do
  case "$1" in
  -f | --force) force=1 ;;
  -u | --upgrade) upgrade=1 ;;
  -n | --dry-run) DRY_RUN=1 ;;
  -y | --yes) export DOTFILES_ASSUME_YES=1 ;;
  --profile)
    shift
    case "${1:-}" in
    personal | work) profile_arg="$1" ;;
    *)
      usage >&2
      exit 2
      ;;
    esac
    ;;
  -h | --help)
    usage
    exit 0
    ;;
  *)
    usage >&2
    exit 2
    ;;
  esac
  shift
done

export DRY_RUN
if [[ -n "$profile_arg" ]]; then
  if is_dry_run; then export DOTFILES_PROFILE="$profile_arg"; else set_profile "$profile_arg"; fi
fi
if is_dry_run; then log_warn "DRY RUN: nothing is changed, this shows what a real run would do"; fi

failed=""
# Keep going after a failing step so one broken download does not block everything else.
step() {
  local label="$1"
  shift
  if ! "$@"; then
    log_error "Step failed: $label"
    failed="${failed:+$failed, }$label"
  fi
}

log_info "Profile: $(get_profile), OS: $(os_name)"

# Read-only, so a conflict stops the run before anything else was changed.
conflicts=0
check_stow_conflicts "$force" || conflicts=1
if ((conflicts)); then
  if ! is_dry_run; then
    log_error "Existing files block stow, nothing was changed. Re-run with --force to replace them."
    exit 1
  fi
  failed="dotfiles (conflicts, a real run needs --force)"
fi

step "system packages" install_manifest_packages
if ((conflicts == 0)) && ! apply_dotfiles "$force"; then
  if ! is_dry_run; then
    log_error "Stowing failed, nothing else was done."
    exit 1
  fi
  failed="${failed:+$failed, }dotfiles (stow reported problems)"
fi
step "rendered config" render_all
step "mise tools" install_mise_tools "$upgrade"
step "neovim" install_neovim "$upgrade"
step "pi" install_pi
step "zsh ecosystem" install_zsh_ecosystem "$upgrade"
step "tmux ecosystem" install_tmux_ecosystem "$upgrade"
step "nerd fonts" install_nerd_fonts
step "herdr-prefix" install_herdr_prefix "$upgrade"
step "homebrew bundle" install_brewfile
report_missing_tools

if [[ -n "$failed" ]]; then
  log_error "Finished with failures: $failed"
  exit 1
fi
if is_dry_run; then
  log_success "Dry run finished, nothing was changed"
else
  log_success "Dotfiles linked, tools installed"
fi
