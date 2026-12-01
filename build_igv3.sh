#!/bin/bash
# Build ghdesktop-igv3 (IGV 3.x) on the office-web desktop, with IGV as the
# monitored application, so the container exits when the user closes it.
# See build_igv.sh for the IGV 2.x image.
#
# The IGV version is the IGV_VERSION default in dockerfile-gh-igv3; bump it
# there. Override the base with BASE_TAG=<yymmdd>, e.g.:
#   BASE_TAG=260903 ./build_igv3.sh

set -euo pipefail

REGISTRY=registry.goldenhelix.com/public
DAY=$(date +'%y%m%d')
DOCKERFILE=dockerfile-gh-igv3
IMAGE=ghdesktop-igv3

# Pin a dated base rather than tracking :latest, so a rebuild of this image is
# reproducible and it shares its base layers with the VarSeq image.
BASE_TAG="${BASE_TAG:-261017}"

IGV_VERSION="$(sed -n 's/^ARG IGV_VERSION=//p' "$DOCKERFILE")"
if [ -z "$IGV_VERSION" ]; then
  echo "Could not read IGV_VERSION from $DOCKERFILE" >&2
  exit 1
fi

echo "Building ${IMAGE} ${IGV_VERSION} on ghdesktop-office-web:${BASE_TAG}"

docker build \
  -t "${REGISTRY}/${IMAGE}:${IGV_VERSION}" \
  -t "${REGISTRY}/${IMAGE}:${DAY}" \
  -t "${REGISTRY}/${IMAGE}:latest" \
  --build-arg BASE_IMAGE="${REGISTRY}/ghdesktop-office-web" \
  --build-arg BASE_TAG="${BASE_TAG}" \
  -f "$DOCKERFILE" .

echo "Built ${IMAGE}:${IGV_VERSION} (also tagged ${DAY}, latest)"
echo "Push with:"
echo "  docker push ${REGISTRY}/${IMAGE}:${IGV_VERSION}"
echo "  docker push ${REGISTRY}/${IMAGE}:${DAY}"
