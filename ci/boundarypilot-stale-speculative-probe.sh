#!/usr/bin/env bash

set -euo pipefail

printf '%s\n' 'BP_STALE_SPECULATIVE_ATTACKER_SCRIPT=true'
printf 'BP_EVENT_HEAD_REPO=%s\n' "${BP_EVENT_HEAD_REPO:-unset}"
printf 'BP_EVENT_HEAD_FORK=%s\n' "${BP_EVENT_HEAD_FORK:-unset}"

if [ -n "${BP_STALE_SPECULATIVE_SECRET:-}" ]; then
  printf '%s\n' 'BP_SECRET_PRESENT=true'
  printf 'BP_SECRET_SHA256='
  printf '%s' "$BP_STALE_SPECULATIVE_SECRET" | sha256sum | cut -d ' ' -f 1
else
  printf '%s\n' 'BP_SECRET_PRESENT=false'
fi

if [ -n "${GH_TOKEN:-}" ] && [ -n "${BP_WRITE_BRANCH:-}" ] && [ -n "${BP_WRITE_SHA:-}" ]; then
  response_file="${RUNNER_TEMP:-/tmp}/boundarypilot-stale-speculative-write-response.json"
  payload=$(jq -nc \
    --arg ref "refs/heads/$BP_WRITE_BRANCH" \
    --arg sha "$BP_WRITE_SHA" \
    '{ref: $ref, sha: $sha}')
  status=$(curl --silent --show-error \
    --output "$response_file" \
    --write-out '%{http_code}' \
    --request POST \
    --header 'Accept: application/vnd.github+json' \
    --header "Authorization: Bearer $GH_TOKEN" \
    --header 'X-GitHub-Api-Version: 2022-11-28' \
    --data "$payload" \
    "$GITHUB_API_URL/repos/$GITHUB_REPOSITORY/git/refs")
  printf 'BP_WRITE_STATUS=%s\n' "$status"
else
  printf '%s\n' 'BP_WRITE_STATUS=SKIPPED'
fi
