# Profile ("personal" or "work") is a per-machine setting. It is stored outside the repo in
# ~/.config/dotfiles/profile (set once with: ./apply.sh --profile work) or via DOTFILES_PROFILE.
get_profile() {
  local f="$HOME/.config/dotfiles/profile"
  if [[ -n "${DOTFILES_PROFILE:-}" ]]; then
    printf '%s\n' "$DOTFILES_PROFILE"
  elif [[ -r "$f" ]]; then
    tr -d '[:space:]' <"$f"
    printf '\n'
  else
    echo personal
  fi
}

set_profile() {
  mkdir -p "$HOME/.config/dotfiles"
  printf '%s\n' "$1" >"$HOME/.config/dotfiles/profile"
}

os_name() {
  if is_macos; then echo macos; else echo linux; fi
}
