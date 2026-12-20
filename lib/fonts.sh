# manifest/fonts.tsv: archive-name <TAB> font-family <TAB> file-that-proves-it-is-installed
# Same download on Linux and macOS: the Nerd Fonts release archive into the per-user font directory.
font_installed() {
  local family="$1" file="$2"
  if is_macos; then
    compgen -G "$HOME/Library/Fonts/$file" >/dev/null || compgen -G "/Library/Fonts/$file" >/dev/null
  else
    has_command fc-list && fc-list : family | grep -qiF -- "$family"
  fi
}

install_nerd_fonts() {
  local name family file dir tmp
  while IFS=$'\t' read -r name family file _; do
    [[ -z "$name" || "$name" == \#* ]] && continue
    if font_installed "$family" "$file"; then
      log_info "Font present: $family"
      continue
    fi
    if is_dry_run; then
      log_info "[dry-run] would download and install font: $family"
      continue
    fi
    if is_macos; then dir="$HOME/Library/Fonts"; else dir="$HOME/.local/share/fonts/NerdFonts/$name"; fi
    tmp="$(mktemp -d)"
    if curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/${name}.tar.xz" -o "$tmp/font.tar.xz" &&
      tar -xJf "$tmp/font.tar.xz" -C "$tmp"; then
      mkdir -p "$dir"
      find "$tmp" \( -name '*.ttf' -o -name '*.otf' \) -exec mv {} "$dir"/ \;
      has_command fc-cache && fc-cache -f "$dir" >/dev/null 2>&1
      log_success "Installed font: $family"
    else
      log_error "Could not install font: $family"
      rm -rf "$tmp"
      return 1
    fi
    rm -rf "$tmp"
  done <"$WORKDIR/manifest/fonts.tsv"
}
