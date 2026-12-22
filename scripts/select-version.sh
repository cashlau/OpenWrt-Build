#!/bin/bash
set -euo pipefail
REQUESTED="${REQUESTED:-}"
if [ -n "$REQUESTED" ]; then
  [[ "$REQUESTED" =~ ^v25\.12\.[0-9]+$ ]] || { echo "Invalid 25.12 tag"; exit 1; }
  git ls-remote --exit-code --refs https://github.com/openwrt/openwrt.git "refs/tags/$REQUESTED"
fi
TAG=$(git ls-remote --tags --refs https://github.com/openwrt/openwrt.git \
  | awk -F/ '{print $NF}' \
  | grep -E '^v25\.12\.[0-9]+$' \
  | sort -V \
  | tail -n1)

if [ -z "$TAG" ]; then
  echo "❌ Failed to fetch latest tag. Stop build."
  exit 1
fi

echo "Latest stable release: $TAG"
[ "${REQUESTED:-$TAG}" = "$TAG" ] && echo "current=true" >> "$GITHUB_OUTPUT"
echo "latest_tag=${REQUESTED:-$TAG}" >> "$GITHUB_OUTPUT"
