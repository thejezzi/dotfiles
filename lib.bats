setup() {
  REPO="$BATS_TEST_DIRNAME"
  source "$REPO/lib.sh"
  export HOME="$(mktemp -d)"
  WORKDIR="$REPO"
}

teardown() {
  rm -rf "$HOME"
}

@test "migrate_stow_links removes dangling symlinks and keeps real files" {
  mkdir -p "$HOME/.config"
  ln -s "$REPO/does-not-exist" "$HOME/.zshrc"
  echo "keep me" > "$HOME/.tmux.conf"

  run migrate_stow_links common
  [ "$status" -eq 1 ]           # real file blocks stow -> abort
  [ ! -L "$HOME/.zshrc" ]       # dangling symlink was removed
  [ "$(cat "$HOME/.tmux.conf")" = "keep me" ]
}

@test "migrate_stow_links is a no-op on a clean home" {
  run migrate_stow_links common
  [ "$status" -eq 0 ]
}

@test "migrate_stow_links with force removes blocking real files" {
  echo "replace me" > "$HOME/.tmux.conf"

  run migrate_stow_links common 1
  [ "$status" -eq 0 ]
  [ ! -e "$HOME/.tmux.conf" ]
}

# ---------------------------------------------------------------------------------------------
# stow
# ---------------------------------------------------------------------------------------------

stub() { # stub NAME BODY: executable in $HOME/bin, which comes first in PATH
  mkdir -p "$HOME/bin"
  printf '#!/bin/sh\n%s\n' "$2" >"$HOME/bin/$1"
  chmod +x "$HOME/bin/$1"
  PATH="$HOME/bin:$PATH"
}

@test "migrate_stow_links accepts files reached through a folded directory symlink" {
  mkdir -p "$HOME/.config"
  ln -s "$REPO/packages/common/.config/ghostty" "$HOME/.config/ghostty"

  run migrate_stow_links common
  [ "$status" -eq 0 ]
}

@test "force keeps a backup of the file it replaces" {
  echo "mine" >"$HOME/.tmux.conf"

  run migrate_stow_links common 1
  [ "$status" -eq 0 ]
  [ "$(cat "$HOME/.tmux.conf.pre-dotfiles")" = "mine" ]
}

@test "apply_dotfiles links every package, keeps directories real and is idempotent" {
  stub uname 'echo Linux'
  run apply_dotfiles 0
  [ "$status" -eq 0 ]
  [ -L "$HOME/.zshrc" ]
  [ -L "$HOME/.config/zsh/conf.d/40-secrets.zsh" ]
  [ -L "$HOME/.pi/agent/keybindings.json" ]
  [ -L "$HOME/.config/mise/conf.d/10-dotfiles.toml" ]
  [ -d "$HOME/.config/ghostty" ]
  [ ! -L "$HOME/.config/ghostty" ]
  [ ! -e "$HOME/.config/zsh/conf.d/10-macos.zsh" ]
  [ ! -e "$HOME/.config/zsh/conf.d/60-work.zsh" ]

  run apply_dotfiles 0
  [ "$status" -eq 0 ]
}

@test "apply_dotfiles converts an old folded directory link into a real directory" {
  mkdir -p "$HOME/.config"
  # stow itself creates relative links, and only those count as its own
  ln -s "$(python3 -c 'import os,sys; print(os.path.relpath(sys.argv[1], sys.argv[2]))' "$REPO/packages/common/.config/ghostty" "$HOME/.config")" "$HOME/.config/ghostty"

  run apply_dotfiles 0
  [ "$status" -eq 0 ]
  [ ! -L "$HOME/.config/ghostty" ]
  [ -L "$HOME/.config/ghostty/config" ]
}

@test "apply_dotfiles on macOS adds the macos package" {
  stub uname 'echo Darwin'

  run apply_dotfiles 0
  [ "$status" -eq 0 ]
  [ -L "$HOME/.config/zsh/conf.d/10-macos.zsh" ]
  [ -L "$HOME/.config/ghostty/config.macos" ]
}

@test "work profile adds the work package only when it exists" {
  WORKDIR="$HOME/repo"
  mkdir -p "$WORKDIR/packages/common"
  DOTFILES_PROFILE=work run stow_packages
  [[ "$output" != *work* ]]
  mkdir -p "$WORKDIR/packages/work"
  DOTFILES_PROFILE=work run stow_packages
  [[ "$output" == *work* ]]
}

@test "the work profile links the work package" {
  stub uname 'echo Linux'
  DOTFILES_PROFILE=work run apply_dotfiles 0
  [ "$status" -eq 0 ]
  [ -L "$HOME/.config/zsh/conf.d/60-work.zsh" ]
}

@test "apply_dotfiles fails when stow fails" {
  mkdir -p "$HOME/old"
  echo old >"$HOME/old/zshrc"
  ln -s "$HOME/old/zshrc" "$HOME/.zshrc"   # a link that points elsewhere blocks stow

  run apply_dotfiles 0
  [ "$status" -eq 1 ]
  [ "$(readlink "$HOME/.zshrc")" = "$HOME/old/zshrc" ]
}

@test "check_stow_conflicts reports blockers and changes nothing, even with force" {
  echo mine >"$HOME/.tmux.conf"
  ln -s "$REPO/does-not-exist" "$HOME/.zshrc"

  run check_stow_conflicts 0
  [ "$status" -eq 1 ]
  run check_stow_conflicts 1
  [ "$status" -eq 0 ]
  [ -L "$HOME/.zshrc" ]
  [ "$(cat "$HOME/.tmux.conf")" = mine ]
  [ ! -e "$HOME/.tmux.conf.pre-dotfiles" ]
}

@test "an identical copy is replaced without force and without a backup" {
  mkdir -p "$HOME/.config/kitty"
  cp "$REPO/packages/common/.config/kitty/kitty.conf" "$HOME/.config/kitty/kitty.conf"

  run check_stow_conflicts 0
  [ "$status" -eq 0 ]
  [ -f "$HOME/.config/kitty/kitty.conf" ]

  run apply_dotfiles 0
  [ "$status" -eq 0 ]
  [ -L "$HOME/.config/kitty/kitty.conf" ]
  [ ! -e "$HOME/.config/kitty/kitty.conf.pre-dotfiles" ]
}

@test "force never overwrites an older backup" {
  echo first >"$HOME/.tmux.conf"
  migrate_stow_links common 1 >/dev/null
  echo second >"$HOME/.tmux.conf"

  run migrate_stow_links common 1
  [ "$status" -eq 0 ]
  [ "$(cat "$HOME/.tmux.conf.pre-dotfiles")" = first ]
  [ "$(cat "$HOME"/.tmux.conf.pre-dotfiles.* )" = second ]
}

@test "apply.sh rejects an unknown profile" {
  run "$REPO/apply.sh" --dry-run --profile wrok
  [ "$status" -eq 2 ]
}

@test "ask accepts y and yes and refuses everything else" {
  echo y | ask "q?" >/dev/null
  echo yes | ask "q?" >/dev/null
  run bash -c 'source "$1/lib.sh"; echo no | ask "q?"' _ "$REPO"
  [ "$status" -eq 1 ]
}

# ---------------------------------------------------------------------------------------------
# rendering
# ---------------------------------------------------------------------------------------------

@test "merge_json merges objects, unions arrays, keeps unknown keys and is idempotent" {
  d="$HOME/j"
  mkdir -p "$d"
  echo '{"keep":1,"list":["a"],"o":{"x":1}}' >"$d/dst.json"
  echo '{"list":["a","b"],"o":{"y":2},"set":true}' >"$d/l1.json"
  echo '{"set":false}' >"$d/l2.json"

  run merge_json "$d/dst.json" "$d/l1.json" "$d/l2.json" "$d/missing.json"
  [ "$status" -eq 0 ]
  [ "$(jq -c . "$d/dst.json")" = '{"keep":1,"list":["a","b"],"o":{"x":1,"y":2},"set":false}' ]

  before="$(cat "$d/dst.json")"
  run merge_json "$d/dst.json" "$d/l1.json" "$d/l2.json"
  [ "$status" -eq 0 ]
  [[ "$output" != *Rendered* ]]
  [ "$(cat "$d/dst.json")" = "$before" ]
}

@test "merge_json writes through a symlink instead of replacing it" {
  d="$HOME/j"
  mkdir -p "$d"
  echo '{"a":1}' >"$d/real.json"
  ln -s "$d/real.json" "$d/link.json"
  echo '{"b":2}' >"$d/layer.json"

  run merge_json "$d/link.json" "$d/layer.json"
  [ "$status" -eq 0 ]
  [ -L "$d/link.json" ]
  [ "$(jq -c . "$d/real.json")" = '{"a":1,"b":2}' ]
}

@test "merge_json creates the file when it does not exist yet" {
  echo '{"b":2}' >"$HOME/layer.json"
  run merge_json "$HOME/new/dst.json" "$HOME/layer.json"
  [ "$status" -eq 0 ]
  [ "$(jq -c . "$HOME/new/dst.json")" = '{"b":2}' ]
}

@test "merge_json ignores formatting differences" {
  echo '{"b":2}' >"$HOME/layer.json"
  printf '{"b":2}' >"$HOME/dst.json"

  run merge_json "$HOME/dst.json" "$HOME/layer.json"
  [ "$status" -eq 0 ]
  [[ "$output" != *Rendered* ]]
}

@test "render_secrets lists existing gpg files from the shared and the local manifest" {
  mkdir -p "$HOME/.config/dotfiles"
  printf 'LOCAL_KEY\tlocal.gpg\nGONE_KEY\tgone.gpg\n' >"$HOME/.config/dotfiles/secrets.tsv"
  touch "$HOME/openrouter.gpg" "$HOME/local.gpg"
  out="$HOME/.config/zsh/conf.d/50-secrets.zsh"

  run render_secrets
  [ "$status" -eq 0 ]
  grep -qF '_load_secret OPENROUTER_API_KEY "$HOME/openrouter.gpg"' "$out"
  grep -qF '_load_secret LOCAL_KEY "$HOME/local.gpg"' "$out"
  run grep -E 'GONE_KEY|GEMINI' "$out"
  [ "$status" -ne 0 ]

  run render_secrets
  [[ "$output" != *Rendered* ]]
}

@test "_load_secret exports a decrypted value, also without zsh-defer" {
  stub gpg 'echo s3cret'
  touch "$HOME/x.gpg"
  run zsh -c 'source "$1"; _load_secret FOO "$HOME/x.gpg"; echo "$FOO"' _ \
    "$REPO/packages/common/.config/zsh/conf.d/40-secrets.zsh"
  [ "$status" -eq 0 ]
  [ "$output" = s3cret ]
}

@test "render_secrets removes the generated file of the first version but not a hand-written one" {
  old="$HOME/.config/zsh/conf.d/50-work.zsh"
  mkdir -p "$(dirname "$old")"
  echo "# generated by apply.sh (profile: work), do not edit" >"$old"
  run render_secrets
  [ ! -e "$old" ]

  echo "mine" >"$old"
  run render_secrets
  [ "$(cat "$old")" = "mine" ]
}

@test "render_pi layers base, os and profile and is idempotent" {
  DOTFILES_PROFILE=work run render_pi
  [ "$status" -eq 0 ]
  [ "$(jq -r .defaultProvider "$HOME/.pi/agent/settings.json")" = "openai-codex" ]
  [ "$(jq '.packages | index("git:github.com/thejezzi/pi-notes") != null' "$HOME/.pi/agent/settings.json")" = true ]
  [ "$(jq '.mcpServers | has("drawio") and has("playwright") and has("bitbucket") and (has("camoufox") | not)' "$HOME/.pi/agent/mcp.json")" = true ]

  DOTFILES_PROFILE=work run render_pi
  [[ "$output" != *Rendered* ]]
}

@test "profile is stored outside the repo and the environment wins" {
  [ "$(get_profile)" = personal ]
  set_profile work
  [ "$(get_profile)" = work ]
  [ "$(DOTFILES_PROFILE=personal get_profile)" = personal ]
}

# ---------------------------------------------------------------------------------------------
# installers
# ---------------------------------------------------------------------------------------------

@test "install_manifest_packages only requests packages whose command is missing" {
  stub uname 'echo Linux'
  printf 'sh\tshpkg\tshpkg\nzz-missing-cmd\tfedpkg\tmacpkg\nzz-other\t-\t-\n' >"$HOME/p.tsv"
  system_install() { echo "$*" >"$HOME/asked"; }

  run install_manifest_packages "$HOME/p.tsv"
  [ "$status" -eq 0 ]
  [ "$(cat "$HOME/asked")" = "fedpkg" ]
}

@test "install_manifest_packages picks the macOS package on macOS and asks for nothing when all is there" {
  stub uname 'echo Darwin'
  printf 'zz-missing-cmd\tfedpkg\tmacpkg\n' >"$HOME/p.tsv"
  system_install() { echo "$*" >"$HOME/asked"; }
  run install_manifest_packages "$HOME/p.tsv"
  [ "$(cat "$HOME/asked")" = "macpkg" ]

  rm "$HOME/asked"
  printf 'sh\tx\tx\n' >"$HOME/p.tsv"
  run install_manifest_packages "$HOME/p.tsv"
  [ ! -e "$HOME/asked" ]
}

@test "git_sync clones once and only pulls with upgrade" {
  r="$HOME/remote"
  git init -q "$r"
  git -C "$r" -c user.email=a@b -c user.name=t commit -q --allow-empty -m one

  run git_sync "file://$r" "$HOME/clone" 0
  [ "$status" -eq 0 ]
  [ -d "$HOME/clone/.git" ]

  git -C "$r" -c user.email=a@b -c user.name=t commit -q --allow-empty -m two
  run git_sync "file://$r" "$HOME/clone" 0
  [ "$(git -C "$HOME/clone" rev-list --count HEAD)" = 1 ]
  run git_sync "file://$r" "$HOME/clone" 1
  [ "$(git -C "$HOME/clone" rev-list --count HEAD)" = 2 ]
}

@test "git_sync refuses a directory that is not a repository" {
  mkdir "$HOME/plain"
  run git_sync "file://$HOME/none" "$HOME/plain" 0
  [ "$status" -eq 1 ]
}

@test "install_tmux_ecosystem clones tpm and every declared plugin, skipping comments" {
  printf "set -g @plugin 'tmux-plugins/tpm'\nset -g @plugin 'a/one'\n# set -g @plugin 'a/off'\nset -g @plugin \"b/two\" # note\n" >"$HOME/.tmux.conf"
  git_sync() { echo "$2" >>"$HOME/calls"; }

  run install_tmux_ecosystem 0
  [ "$status" -eq 0 ]
  [ "$(cat "$HOME/calls")" = "$(printf '%s\n' "$HOME/.tmux/plugins/tpm" "$HOME/.tmux/plugins/one" "$HOME/.tmux/plugins/two")" ]
}

@test "install_zsh_ecosystem clones oh-my-zsh and every manifest plugin" {
  git_sync() { echo "$2" >>"$HOME/calls"; }

  run install_zsh_ecosystem 0
  [ "$status" -eq 0 ]
  grep -qF "$HOME/.oh-my-zsh" "$HOME/calls"
  grep -qF "custom/plugins/zsh-defer" "$HOME/calls"
  grep -qF "custom/plugins/fzf-tab" "$HOME/calls"
}

@test "install_nerd_fonts skips a font that is already installed" {
  stub uname 'echo Linux'
  stub fc-list 'echo "FiraCode Nerd Font"'
  stub curl 'echo called >>"$HOME/curl.log"; exit 1'

  run install_nerd_fonts
  [ "$status" -eq 0 ]
  [ ! -e "$HOME/curl.log" ]
}

@test "install_nerd_fonts fails loudly when a missing font cannot be downloaded" {
  stub fc-list 'true'
  stub curl 'exit 1'

  run install_nerd_fonts
  [ "$status" -eq 1 ]
}

@test "install_nerd_fonts detects an installed font by file on macOS" {
  stub uname 'echo Darwin'
  stub curl 'echo called >>"$HOME/curl.log"; exit 1'
  mkdir -p "$HOME/Library/Fonts"
  touch "$HOME/Library/Fonts/FiraCodeNerdFont-Regular.ttf"

  run install_nerd_fonts
  [ "$status" -eq 0 ]
  [ ! -e "$HOME/curl.log" ]
}

@test "install_neovim does nothing when a stamped build exists" {
  mkdir -p "$HOME/.local/bin" "$HOME/.local/state/dotfiles"
  stub_nvim="$HOME/.local/bin/nvim"
  printf '#!/bin/sh\n' >"$stub_nvim"
  chmod +x "$stub_nvim"
  echo abc >"$HOME/.local/state/dotfiles/neovim.rev"
  git() { echo "$*" >>"$HOME/git.log"; }

  run install_neovim 0
  [ "$status" -eq 0 ]
  [ ! -e "$HOME/git.log" ]
}

@test "install_neovim --upgrade rebuilds only when the upstream commit changed" {
  mkdir -p "$HOME/.local/bin" "$HOME/.local/state/dotfiles"
  printf '#!/bin/sh\n' >"$HOME/.local/bin/nvim"
  chmod +x "$HOME/.local/bin/nvim"
  echo abc >"$HOME/.local/state/dotfiles/neovim.rev"
  git() {
    if [ "$1" = ls-remote ]; then printf '%s\trefs/tags/stable\n' "$REMOTE_REV"; else echo "$*" >>"$HOME/git.log"; fi
  }
  make() { echo "$*" >>"$HOME/make.log"; }

  REMOTE_REV=abc run install_neovim 1
  [ "$status" -eq 0 ]
  [ ! -e "$HOME/make.log" ]

  REMOTE_REV=def run install_neovim 1
  [ "$status" -eq 0 ]
  [ "$(wc -l <"$HOME/make.log")" -eq 2 ]
  grep -q "CMAKE_INSTALL_PREFIX=$HOME/.local install" "$HOME/make.log"
  [ "$(cat "$HOME/.local/state/dotfiles/neovim.rev")" = def ]
}

@test "install_mise_tools installs only when something is missing" {
  stub mise 'if [ "$1" = ls ]; then printf "%s" "$MISE_MISSING"; else echo "$*" >>"$HOME/mise.log"; fi'

  MISE_MISSING="" run install_mise_tools 0
  [ ! -e "$HOME/mise.log" ]
  MISE_MISSING="fzf" run install_mise_tools 0
  [ "$(cat "$HOME/mise.log")" = "install" ]
}

@test "install_pi is a no-op when pi already exists" {
  stub pi 'true'
  stub curl 'echo called >>"$HOME/curl.log"'
  run install_pi
  [ "$status" -eq 0 ]
  [ ! -e "$HOME/curl.log" ]
}

@test "install_herdr_prefix needs herdr-app and does not run twice" {
  run install_herdr_prefix 0
  [ "$status" -eq 0 ]

  stub herdr-app 'true'
  mkdir -p "$HOME/.config/herdr-app/mods/prefix"
  git_sync() { echo called >>"$HOME/git.log"; }
  run install_herdr_prefix 0
  [ "$status" -eq 0 ]
  [ ! -e "$HOME/git.log" ]
}

# ---------------------------------------------------------------------------------------------
# repository content
# ---------------------------------------------------------------------------------------------

@test "templates are valid JSON" {
  for f in "$REPO"/templates/pi/*.json; do jq empty "$f"; done
}

@test "manifests are well formed" {
  while IFS=$'\t' read -r a b c; do
    [[ -z "$a" || "$a" == \#* ]] && continue
    [ -n "$b" ]
    [ -n "$c" ]
  done <"$REPO/manifest/packages.tsv"
  while IFS=$'\t' read -r a b; do
    [[ -z "$a" || "$a" == \#* ]] && continue
    [ -n "$b" ]
  done <"$REPO/manifest/zsh-plugins.tsv"
}

@test "the secret scan is clean" {
  run "$REPO/scripts/secret-scan.sh"
  [ "$status" -eq 0 ]
}

# ---------------------------------------------------------------------------------------------
# dry run
# ---------------------------------------------------------------------------------------------

@test "dry run lists what stow would link and changes nothing" {
  DRY_RUN=1 run apply_dotfiles 0
  [ "$status" -eq 0 ]
  [[ "$output" == *"LINK: .zshrc"* ]]
  [ -z "$(ls -A "$HOME")" ]
}

@test "dry run: system_install announces the install and never calls sudo" {
  stub uname 'echo Linux'
  is_fedora() { return 0; }
  stub sudo 'echo called >>"$HOME/sudo.log"'
  DRY_RUN=1 run system_install zz-not-a-package
  [ "$status" -eq 0 ]
  [[ "$output" == *"would run: sudo dnf install zz-not-a-package"* ]]
  [ ! -e "$HOME/sudo.log" ]
}

@test "dry run: merge_json shows a diff and writes nothing" {
  echo '{"b":2}' >"$HOME/layer.json"
  DRY_RUN=1 run merge_json "$HOME/dst.json" "$HOME/layer.json"
  [ "$status" -eq 0 ]
  [[ "$output" == *"would change"* ]]
  [[ "$output" == *'"b": 2'* ]]
  [ ! -e "$HOME/dst.json" ]
}

@test "dry run: render_secrets writes nothing" {
  touch "$HOME/openrouter.gpg"

  DRY_RUN=1 run render_secrets
  [ "$status" -eq 0 ]
  [[ "$output" == *"would write"* ]]
  [ ! -e "$HOME/.config/zsh/conf.d/50-secrets.zsh" ]
}

@test "dry run: git_sync, fonts, pi and neovim only announce" {
  stub curl 'echo called >>"$HOME/curl.log"'
  stub fc-list 'true'
  has_command() { return 1; }
  git() { if [ "$1" = ls-remote ]; then printf 'abc\trefs/tags/stable\n'; else echo "$*" >>"$HOME/git.log"; fi; }
  make() { echo "$*" >>"$HOME/make.log"; }
  export DRY_RUN=1

  run git_sync "file://$HOME/none" "$HOME/clone" 0
  [[ "$output" == *"would clone"* ]]
  run install_nerd_fonts
  [[ "$output" == *"would download"* ]]
  run install_pi
  [[ "$output" == *"pi.dev/install.sh"* ]]
  run install_neovim 0
  [[ "$output" == *"would build neovim"* ]]

  [ ! -e "$HOME/clone" ]
  [ ! -e "$HOME/curl.log" ]
  [ ! -e "$HOME/git.log" ]
  [ ! -e "$HOME/make.log" ]
}

@test "dry run: a whole apply.sh run in an empty home changes nothing" {
  stub sudo 'echo called >>"$HOME/sudo.log"'
  before="$(find "$HOME" | sort)"
  HOME="$HOME" run "$REPO/apply.sh" --dry-run --profile work
  [ "$(find "$HOME" | sort)" = "$before" ]
  [[ "$output" == *"DRY RUN"* ]]
  [ ! -e "$HOME/.config/dotfiles/profile" ]
}

@test "install_pi downloads the installer and runs it without a terminal" {
  has_command() { [[ "$1" != pi ]] && command -v "$1" >/dev/null; }
  stub node 'true'
  stub curl 'while [ $# -gt 0 ]; do [ "$1" = -o ] && out="$2"; shift; done; echo "echo ran >>\"\$HOME/pi.log\"; [ -t 0 ] && echo tty >>\"\$HOME/pi.log\"; true" >"$out"'

  run install_pi
  [ "$status" -eq 0 ]
  [ "$(cat "$HOME/pi.log")" = "ran" ]
}

@test "install_pi refuses without node instead of letting the installer ask" {
  has_command() { [[ "$1" != pi && "$1" != node ]] && command -v "$1" >/dev/null; }
  run install_pi
  [ "$status" -eq 1 ]
  [[ "$output" == *"Node.js"* ]]
}
