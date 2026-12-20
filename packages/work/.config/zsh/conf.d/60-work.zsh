# Work profile only (packages/work). Loaded by ~/.zshrc after the shared settings.
export TMUX_SESSIONIZER_PATHS="$TMUX_SESSIONIZER_PATHS $HOME/code/check24"

# Forti client may have some problems, just kill the damn thing. It's not worth solving as
# somebody already works on a replacement.
killforti() {
  sudo pkill -f FortiClient
  sudo pkill -f Fortinet
  sudo pkill -f fct
}
