#!/bin/bash
# Local manual-build helper for the LibreTexts default-env-lite image.
#
# Usage:
#   ./build.sh                 # builds the lite (thebe) image from repo root
#
# To get cache reuse on rebuilds, pull the previous tag first so
# repo2docker can layer-cache against it:
#   docker pull libretextsbinder/default-env-lite:<prev-hash>
# then pass that tag via PREV_TAG=... ./build.sh
#
# Push manually after building (we don't push here):
#   docker push libretextsbinder/default-env-lite:<hash>

set -euo pipefail

GIT_HASH="$(git rev-parse --short HEAD)"
REGISTRY="${REGISTRY:-libretextsbinder}"
PREV_TAG="${PREV_TAG:-}"

image_name="${REGISTRY}/default-env-lite:${GIT_HASH}"

cache_args=()
if [[ -n "$PREV_TAG" ]]; then
  cache_args=(--cache-from "${image_name%:*}:${PREV_TAG}")
fi

echo ">> Building ${image_name}"
jupyter-repo2docker \
  --no-run \
  --user-name jovyan \
  --image-name "$image_name" \
  "${cache_args[@]}" \
  .
