# Root of the repository. Modules in lib/ are loaded at the end of this file.
: "${WORKDIR:=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"

# ANSI color encoding
ANSI_RESET=$'\033[0m'
ANSI_RED=$'\033[31m'
ANSI_GREEN=$'\033[32m'
ANSI_YELLOW=$'\033[33m'
ANSI_BLUE=$'\033[34m'

color() {
  local code="$1"
  local msg="$2"

  printf '%b' "${code}${msg}${ANSI_RESET}"
}

log_info() {
  printf '[%s] %s\n' "$(color "${ANSI_BLUE}" "INFO")" "$*"
}

log_success() {
  printf '[%s] %s\n' "$(color "${ANSI_GREEN}" "OK")" "$*"
}

log_warn() {
  printf '[%s] %s\n' "$(color "${ANSI_YELLOW}" "WARN")" "$*"
}

log_error() {
  printf '[%s] %s\n' "$(color "${ANSI_RED}" "ERROR")" "$*" >&2
}

has_command() {
  local cmd="$1"
  command -v "$cmd" &>/dev/null
}

is_macos() {
  [[ "$(uname -s)" == "Darwin" ]]
}

is_fedora() {
  [[ -f "/etc/os-release" ]] && grep -qi "ID=fedora" /etc/os-release
}

# Load the modules (lib/*.sh).
for _dotfiles_module in "${WORKDIR}"/lib/*.sh; do
  # shellcheck source=/dev/null
  source "$_dotfiles_module"
done
unset _dotfiles_module
