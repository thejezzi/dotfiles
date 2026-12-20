# API keys from GPG files. apply.sh generates 50-secrets.zsh with one _load_secret line per file
# listed in manifest/secrets.tsv and ~/.config/dotfiles/secrets.tsv.

# A lock left behind by a crashed gpg would make every new shell hang.
_gpg_unlock_stale_pubring_lock() {
  local lock_file="$HOME/.gnupg/public-keys.d/pubring.db.lock"
  [[ -f "$lock_file" ]] || return 0

  # lock format: "<pid>\n<host>"
  local lock_pid
  lock_pid="$(head -n 1 "$lock_file" 2>/dev/null | tr -cd '0-9')"

  if [[ -n "$lock_pid" ]] && ! kill -0 "$lock_pid" 2>/dev/null; then
    rm -f "$HOME/.gnupg/public-keys.d/pubring.db.lock" "$HOME/.gnupg/public-keys.d/.#lk"*
  fi
}

# macOS has no `timeout`; Homebrew coreutils ships `gtimeout`. Without both, gpg runs unguarded.
_secret_timeout() {
  if command -v timeout &>/dev/null; then
    timeout "$@"
  elif command -v gtimeout &>/dev/null; then
    gtimeout "$@"
  else
    shift
    "$@"
  fi
}

_export_secret() {
  local var_name="$1" encrypted_file="$2" secret
  [[ -n "$var_name" && -f "$encrypted_file" ]] || return 0
  command -v gpg &>/dev/null || return 0

  _gpg_unlock_stale_pubring_lock
  secret="$(_secret_timeout 1 gpg -q --batch --no-tty -d "$encrypted_file" 2>/dev/null || true)"
  [[ -n "$secret" ]] && export "$var_name=$secret"
  return 0
}

# After the first prompt when zsh-defer exists, right away otherwise.
_load_secret() {
  if (( $+functions[zsh-defer] )); then
    zsh-defer _export_secret "$@"
  else
    _export_secret "$@"
  fi
}
