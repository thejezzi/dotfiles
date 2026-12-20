# macOS only (packages/macos). Loaded by ~/.zshrc from ~/.config/zsh/conf.d.

# SSH agent with FIDO2 security keys
export SSH_AUTH_SOCK="$HOME/.ssh/agent.sock"
export SSH_SK_PROVIDER="/opt/homebrew/opt/openssh-sk-provider/lib/sk-libfido2.dylib"
# Use the macOS OpenSSH, not Homebrew's, even when the PATH was inherited
path=("${(@)path:#/opt/homebrew/opt/openssh/bin}")

# cdg: jump into a repository known to grover (only useful where grover is installed)
if command -v grover &> /dev/null; then
  alias cdg='cd "$(grover list | fzf | xargs grover path)"'
fi
