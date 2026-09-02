#!/bin/bash
# Launcher for the voice-trainer LaunchAgents.
#
# One host's plist named /usr/local/bin/node directly. That binary no longer
# exists there (node lives only under nvm now), but the already-running process
# held the deleted file's inode and kept serving — so the service looked healthy
# while being unable to survive its next restart. Resolving node at launch time
# means an nvm version bump cannot silently re-break it.
#
# The other host still does have /usr/local/bin/node, so this script has to work
# either way: it takes whatever node it can find, in preference order.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

export NVM_DIR="${NVM_DIR:-${HOME}/.nvm}"

NODE=""
if [ -s "${NVM_DIR}/nvm.sh" ]; then
  # shellcheck disable=SC1091
  . "${NVM_DIR}/nvm.sh" --no-use
  NODE="$(nvm which default 2>/dev/null || true)"
fi
[ -x "${NODE}" ] || NODE="$(command -v node || true)"
[ -x "${NODE}" ] || { for c in /usr/local/bin/node /opt/homebrew/bin/node; do [ -x "$c" ] && NODE="$c" && break; done; }

if [ ! -x "${NODE}" ]; then
  echo "[voice-trainer] FATAL: no usable node found (NVM_DIR=${NVM_DIR})" >&2
  exit 78   # EX_CONFIG — a configuration problem, not a crash to restart-loop on
fi

echo "[voice-trainer] launching with ${NODE} ($("${NODE}" -v))"
exec "${NODE}" server/index.js
