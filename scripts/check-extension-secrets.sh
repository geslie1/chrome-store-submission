#!/usr/bin/env bash
set -euo pipefail

source_dir="${1:-}"
if [[ -z "$source_dir" || ! -d "$source_dir" ]]; then
  echo "Usage: $0 <extension-source-directory>" >&2
  exit 2
fi

cd -- "$source_dir"

found=0

while IFS= read -r path; do
  [[ -z "$path" ]] && continue
  printf 'Sensitive filename: %s\n' "$path" >&2
  found=1
done < <(
  find . -type f \
    \( -name '.env' -o -name '.env.*' -o -name '*.pem' -o -name '*.key' \
       -o -name '*.p12' -o -name '*.pfx' -o -name '.npmrc' -o -name '.pypirc' \
       -o -name 'id_rsa*' -o -name 'id_ed25519*' -o -iname 'credentials*.json' \
       -o -iname 'secrets*' -o -iname '*cookies*' \) \
    -not -path './.git/*' \
    -not -path './node_modules/*' \
    -print
)

if command -v rg >/dev/null 2>&1; then
  while IFS= read -r path; do
    [[ -z "$path" ]] && continue
    printf 'Credential-like content: %s\n' "$path" >&2
    found=1
  done < <(
    rg --files-with-matches --hidden \
      -g '!.git/**' \
      -g '!node_modules/**' \
      -e '-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----' \
      -e 'AKIA[0-9A-Z]{16}' \
      -e 'ASIA[0-9A-Z]{16}' \
      -e 'gh[pousr]_[A-Za-z0-9_]{20,}' \
      -e 'github_pat_[A-Za-z0-9_]{20,}' \
      -e 'sk_(live|test)_[A-Za-z0-9]{16,}' \
      -e 'xox[baprs]-[A-Za-z0-9-]{10,}' \
      -e 'AIza[0-9A-Za-z_-]{30,}' \
      -e "(api[_-]?key|client[_-]?secret|access[_-]?token|refresh[_-]?token|password)[[:space:]]*[:=][[:space:]]*['\"][^'\"]{8,}['\"]" \
      . || true
  )
else
  echo 'Warning: rg is unavailable; content-based credential scan was skipped.' >&2
  exit 2
fi

if [[ "$found" -ne 0 ]]; then
  echo 'Secret scan failed. Review the reported paths without copying secret values into logs.' >&2
  exit 1
fi

echo 'Secret scan passed.'
