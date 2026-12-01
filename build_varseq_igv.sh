#!/bin/bash
# Build ghdesktop-varseq-igv: the VarSeq image with IGV 3 added as a desktop
# app (VarSeq stays the monitored application). Tagged with the VarSeq
# version of its base, so ghdesktop-varseq-igv:3.1.0 is ghdesktop-varseq:3.1.0
# plus IGV.
#
# The IGV version is the IGV_VERSION default in dockerfile-gh-varseq-igv; bump
# it there. Override the VarSeq base with VS_VERSION=<version>, e.g.:
#   VS_VERSION=3.0.1 ./build_varseq_igv.sh

set -euo pipefail

REGISTRY=registry.goldenhelix.com/public
DAY=$(date +'%y%m%d')
DOCKERFILE=dockerfile-gh-varseq-igv
IMAGE=ghdesktop-varseq-igv

VS_VERSION="${VS_VERSION:-3.1.0}"

IGV_VERSION="$(sed -n 's/^ARG IGV_VERSION=//p' "$DOCKERFILE")"
if [ -z "$IGV_VERSION" ]; then
  echo "Could not read IGV_VERSION from $DOCKERFILE" >&2
  exit 1
fi

echo "Building ${IMAGE}:${VS_VERSION} (IGV ${IGV_VERSION}) on ghdesktop-varseq:${VS_VERSION}"

docker build \
  -t "${REGISTRY}/${IMAGE}:${VS_VERSION}" \
  -t "${REGISTRY}/${IMAGE}:${DAY}" \
  --build-arg BASE_IMAGE="${REGISTRY}/ghdesktop-varseq" \
  --build-arg BASE_TAG="${VS_VERSION}" \
  -f "$DOCKERFILE" .

echo "Built ${IMAGE}:${VS_VERSION} (also tagged ${DAY})"
echo "Push with:"
echo "  docker push ${REGISTRY}/${IMAGE}:${VS_VERSION}"
echo "  docker push ${REGISTRY}/${IMAGE}:${DAY}"
