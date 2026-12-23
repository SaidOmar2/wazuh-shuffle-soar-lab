#!/usr/bin/env bash
# Generate failed SSH logins against YOUR OWN lab VM. No password is guessed.
set -euo pipefail
TARGET="${1:?Usage: $0 <agent_ip>}"
for i in $(seq 1 12); do
  ssh -o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
      -o ConnectTimeout=5 "fakeuser@$TARGET" true 2>/dev/null || true
  echo "attempt $i"
done
