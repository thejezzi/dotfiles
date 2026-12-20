#!/usr/bin/env bash
# Runs inside the container (make test-container): a fresh machine, then apply.sh twice.
set -uo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.local/share/mise/shims:$HOME/.local/bin:$HOME/.pi/agent/bin:$PATH"
fail=0
check() {
  if eval "$2" >/dev/null 2>&1; then echo "ok    $1"; else echo "FAIL  $1"; fail=1; fi
}

echo "===== first run (work profile)"
./apply.sh --yes --profile work 2>&1 | tee /tmp/run1.log
rc1=${PIPESTATUS[0]}
echo "===== second run (must change nothing)"
./apply.sh --yes 2>&1 | tee /tmp/run2.log
rc2=${PIPESTATUS[0]}

echo "===== checks"
check "first run exit code ($rc1)" "[ $rc1 -eq 0 ]"
check "second run exit code ($rc2)" "[ $rc2 -eq 0 ]"
check "second run did not install, clone, build or render anything" "! grep -E 'Cloned|Installed|Building|Rendered|Wrote|Installing|Stowing package.*LINK' /tmp/run2.log"
check "profile was remembered" "[ \"\$(cat ~/.config/dotfiles/profile)\" = work ]"
check "zshrc is a symlink into the repo" "[ -L ~/.zshrc ]"
check "ghostty dir is real" "[ -d ~/.config/ghostty ] && [ ! -L ~/.config/ghostty ]"
check "oh-my-zsh and plugins" "[ -d ~/.oh-my-zsh/custom/plugins/fzf-tab ]"
check "shellfirm installed by mise" "shellfirm --version"
check "tpm and tmux plugins" "[ -d ~/.tmux/plugins/tpm ] && [ -d ~/.tmux/plugins/tmux-sessionx ]"
check "nerd font" "fc-list : family | grep -qi 'FiraCode Nerd Font'"
check "neovim built from source" "[ -x ~/.local/bin/nvim ] && nvim --version | head -1"
check "pi installed" "command -v pi"
check "mise has nothing missing" "[ -z \"\$(mise ls --missing 2>/dev/null)\" ]"
check "pi settings rendered" "jq -e .defaultProvider ~/.pi/agent/settings.json"
check "mcp servers rendered" "jq -e '.mcpServers.drawio and .mcpServers.bitbucket' ~/.pi/agent/mcp.json"
check "zsh starts without errors" "[ -z \"\$(zsh -ic exit 2>&1 | grep -iE 'error|not found|no such')\" ]"
exit $fail
