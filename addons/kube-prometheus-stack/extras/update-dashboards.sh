#!/usr/bin/env bash
# Refresh the vendored dashboards from dotdc/grafana-dashboards-kubernetes.
# Usage: ./update-dashboards.sh [tag]   (default: latest release tag)
set -euo pipefail

REPO=https://github.com/dotdc/grafana-dashboards-kubernetes
DEST="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/dashboards"
DASHBOARDS=(
  k8s-addons-prometheus
  k8s-system-api-server
  k8s-system-coredns
  k8s-views-global
  k8s-views-namespaces
  k8s-views-nodes
  k8s-views-pods
)

TAG="${1:-$(git ls-remote --tags --refs --sort=-v:refname "$REPO" 'v*' | sed -n '1s|.*refs/tags/||p')}"
[ -n "$TAG" ] || { echo "could not determine the latest tag" >&2; exit 1; }

SRC=$(mktemp -d)
trap 'rm -rf "$SRC"' EXIT
git -c advice.detachedHead=false clone -q --depth 1 --branch "$TAG" "$REPO" "$SRC"

# Validate everything before touching the existing copies.
for d in "${DASHBOARDS[@]}"; do
  jq empty "$SRC/dashboards/$d.json"
done

mkdir -p "$DEST"
for d in "${DASHBOARDS[@]}"; do
  cp "$SRC/dashboards/$d.json" "$DEST/"
done

echo "Updated ${#DASHBOARDS[@]} dashboards to $TAG ($(git -C "$SRC" rev-parse HEAD))"
echo "Review with: git diff -- \"$DEST\""
