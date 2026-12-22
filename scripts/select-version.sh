#!/bin/bash
set -euo pipefail
REQUESTED="${REQUESTED:-}"
if [ -n "$REQUESTED" ]; then
  [[ "$REQUESTED" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Expected a stable release tag"; exit 1; }
  git ls-remote --exit-code --refs https://github.com/openwrt/openwrt.git "refs/tags/$REQUESTED"
fi
TAG=$(git ls-remote --tags --refs https://github.com/openwrt/openwrt.git \
  | sed -n 's|^.*[[:space:]]refs/tags/||p' \
  | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' \
  | sort -V \
  | tail -n1)

if [ -z "$TAG" ]; then
  echo "❌ Failed to fetch latest tag. Stop build."
  exit 1
fi

echo "Latest stable release: $TAG"
[ "${REQUESTED:-$TAG}" = "$TAG" ] && echo "current=true" >> "$GITHUB_OUTPUT"
echo "latest_tag=${REQUESTED:-$TAG}" >> "$GITHUB_OUTPUT"

wifi=stock
if [ "${STOCK_WIFI:-false}" != true ]; then
  wifi=$(python3 scripts/mt7925.py "$RUNNER_TEMP/mt7925")
fi
echo "wifi=$wifi" >> "$GITHUB_OUTPUT"
echo "build_key=${REQUESTED:-$TAG}:$wifi" >> "$GITHUB_OUTPUT"
