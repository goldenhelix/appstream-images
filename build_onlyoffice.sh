#!/bin/bash
# Build ghdesktop-onlyoffice: the office-web desktop with OnlyOffice as the
# monitored application, so the container exits when the user closes it.
#
# Override the base with BASE_TAG=<yymmdd>, e.g. to rebuild an older image:
#   BASE_TAG=260831 ./build_onlyoffice.sh

set -euo pipefail

REGISTRY=registry.goldenhelix.com/public
DAY=$(date +'%y%m%d')

# Pin a dated base rather than tracking :latest, so a rebuild of this image is
# reproducible and it is clear which base a given onlyoffice image carries.
BASE_TAG="${BASE_TAG:-260903}"
BASE="${REGISTRY}/ghdesktop-office-web:${BASE_TAG}"

# The OnlyOffice version is whatever the base image installed: its installer
# fetches the current release rather than pinning one, so a hardcoded version
# here silently drifts from the contents. Read it back out of the base instead.
OO_VERSION="$(docker run --rm --entrypoint dpkg-query "$BASE" \
  -W -f='${Version}' onlyoffice-desktopeditors | cut -d- -f1)"

if [ -z "$OO_VERSION" ]; then
  echo "Could not read the OnlyOffice version from $BASE" >&2
  exit 1
fi

echo "Building ghdesktop-onlyoffice ${OO_VERSION} on ${BASE}"

docker build \
  -t "${REGISTRY}/ghdesktop-onlyoffice:${OO_VERSION}" \
  -t "${REGISTRY}/ghdesktop-onlyoffice:${DAY}" \
  -t "${REGISTRY}/ghdesktop-onlyoffice:latest" \
  --build-arg BASE_IMAGE="${BASE}" \
  -f dockerfile-gh-onlyoffice .

echo "Built ghdesktop-onlyoffice:${OO_VERSION} (also tagged ${DAY}, latest)"
echo "Push with:"
echo "  docker push ${REGISTRY}/ghdesktop-onlyoffice:${OO_VERSION}"
echo "  docker push ${REGISTRY}/ghdesktop-onlyoffice:${DAY}"
