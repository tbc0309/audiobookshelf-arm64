#!/usr/bin/env bash
set -Eeuo pipefail

requested="${1:-latest}"
if [[ "$requested" != "latest" && -n "$requested" ]]; then
  version="${requested#v}"
else
  api='https://api.github.com/repos/advplyr/audiobookshelf/releases/latest'
  headers=(-H 'Accept: application/vnd.github+json')
  if [[ -n "${GH_TOKEN:-}" ]]; then
    headers+=(-H "Authorization: Bearer $GH_TOKEN")
  fi
  response="$(curl -fsSL --retry 3 --connect-timeout 15 "${headers[@]}" "$api")"
  version="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"].removeprefix("v"))' <<< "$response")"
fi

[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]] || {
  echo 'Invalid or missing Audiobookshelf version' >&2
  exit 1
}
printf '%s\n' "$version"
