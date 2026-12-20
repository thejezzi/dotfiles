# Oh My Zsh plus the custom plugins listed in manifest/zsh-plugins.tsv (name <TAB> git url).
install_zsh_ecosystem() {
  local upgrade="${1:-0}" plugins="$HOME/.oh-my-zsh/custom/plugins" name url
  git_sync https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh" "$upgrade" || return 1
  while IFS=$'\t' read -r name url _; do
    [[ -z "$name" || "$name" == \#* ]] && continue
    git_sync "$url" "$plugins/$name" "$upgrade" || return 1
  done <"$WORKDIR/manifest/zsh-plugins.tsv"
}

# TPM plus every plugin the tmux.conf declares (cloned directly, so no running tmux is needed).
install_tmux_ecosystem() {
  local upgrade="${1:-0}" conf="$HOME/.tmux.conf" root="$HOME/.tmux/plugins" spec
  git_sync https://github.com/tmux-plugins/tpm.git "$root/tpm" "$upgrade" || return 1
  # A dry run happens before stow, so fall back to the tmux.conf in the repo.
  if [[ ! -r "$conf" ]] && is_dry_run; then conf="$WORKDIR/packages/common/.tmux.conf"; fi
  [[ -r "$conf" ]] || return 0
  while IFS= read -r spec; do
    [[ -z "$spec" || "$spec" == tmux-plugins/tpm ]] && continue
    git_sync "https://github.com/${spec}.git" "$root/${spec##*/}" "$upgrade" || return 1
  done < <(sed -nE "s/^[[:space:]]*set(-option)?[[:space:]]+-g[[:space:]]+@plugin[[:space:]]+['\"]([^'\"]+)['\"].*/\2/p" "$conf")
}
