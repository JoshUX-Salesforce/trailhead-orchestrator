#!/usr/bin/env bash
set -euo pipefail

FILE="${1:-config/targets.yml}"

if [[ ! -f "$FILE" ]]; then
  echo "ERROR: target file not found: $FILE" >&2
  exit 1
fi

if ! command -v yq >/dev/null 2>&1; then
  echo "ERROR: yq is required for validation. Install mikefarah/yq v4+." >&2
  exit 1
fi

if ! yq -e '.targets and (.targets | type == "!!seq") and (.targets | length > 0)' "$FILE" >/dev/null; then
  echo "ERROR: $FILE must contain a non-empty targets array" >&2
  exit 1
fi

count=$(yq '.targets | length' "$FILE")
for ((i=0; i<count; i++)); do
  repo=$(yq -r ".targets[$i].repo // \"\"" "$FILE")
  workflow=$(yq -r ".targets[$i].workflow // \"\"" "$FILE")
  ref=$(yq -r ".targets[$i].ref // \"main\"" "$FILE")
  enabled=$(yq -r ".targets[$i].enabled // true" "$FILE")

  if [[ -z "$repo" || ! "$repo" =~ ^[^/]+/[^/]+$ ]]; then
    echo "ERROR: targets[$i].repo must be owner/name (got '$repo')" >&2
    exit 1
  fi

  if [[ -z "$workflow" ]]; then
    echo "ERROR: targets[$i].workflow is required (repo '$repo')" >&2
    exit 1
  fi

  if [[ -z "$ref" ]]; then
    echo "ERROR: targets[$i].ref must not be empty (repo '$repo')" >&2
    exit 1
  fi

  if [[ "$enabled" != "true" && "$enabled" != "false" ]]; then
    echo "ERROR: targets[$i].enabled must be true/false (repo '$repo')" >&2
    exit 1
  fi
done

echo "Validated $count target(s) in $FILE"
