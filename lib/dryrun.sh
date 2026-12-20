# DRY_RUN=1 (./apply.sh --dry-run): every check still runs for real, but nothing is changed.
is_dry_run() { [[ "${DRY_RUN:-0}" == 1 ]]; }

# mutate CMD...: run the command, or only announce it in dry-run mode.
mutate() {
  if is_dry_run; then
    log_info "[dry-run] would run: $*"
    return 0
  fi
  "$@"
}
