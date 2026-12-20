#!/usr/bin/env bash
# Looks for credentials in tracked and untracked files. Prints file:line and the rule, never the match.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

patterns=(
  'AKIA[0-9A-Z]{16}|aws access key'
  '-----BEGIN [A-Z ]*PRIVATE KEY-----|private key'
  'gh[pousr]_[A-Za-z0-9]{30,}|github token'
  'xox[baprs]-[A-Za-z0-9-]{10,}|slack token'
  'sk-[A-Za-z0-9_-]{20,}|api key (sk-)'
  'eyJ[A-Za-z0-9_-]{15,}\.[A-Za-z0-9_-]{15,}\.|jwt'
  "(api[_-]?key|token|secret|passw(or)?d|authorization)[\"']?[[:space:]]*[:=][[:space:]]*[\"']?[A-Za-z0-9_./+=-]{20,}|credential assignment"
)

found=0
while IFS= read -r f; do
  [[ -f "$f" ]] || continue
  case "$f" in scripts/secret-scan.sh | *.png | *.jpg | *.gif | *.webp | *.ttf | *.lock) continue ;; esac
  for entry in "${patterns[@]}"; do
    rx="${entry%|*}"
    name="${entry##*|}"
    while IFS= read -r n; do
      echo "$f:$n: possible $name"
      found=1
    done < <(grep -nEI -- "$rx" "$f" 2>/dev/null | cut -d: -f1)
  done
done < <(git ls-files -co --exclude-standard)

if ((found)); then
  echo "Possible secrets found (see above)."
  exit 1
fi
echo "No secrets found."
