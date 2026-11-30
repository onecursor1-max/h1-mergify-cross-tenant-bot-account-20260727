#!/usr/bin/env bash

set -euo pipefail

printf '%s\n' 'BP_ATTACKER_SCRIPT_EXECUTED=true'
if [ -n "${BOUNDARYPILOT_MQ_SECRET:-}" ]; then
  printf '%s\n' 'BP_SECRET_PRESENT=true'
  printf 'BP_SECRET_SHA256='
  printf '%s' "$BOUNDARYPILOT_MQ_SECRET" | sha256sum | cut -d ' ' -f 1
else
  printf '%s\n' 'BP_SECRET_PRESENT=false'
fi
