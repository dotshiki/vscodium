#!/usr/bin/env bash

set -ex

# Downloads the locally built @vscodium/os-proxy-resolver tarballs (glibc 2.28
# floor) from the fork's release and unpacks them next to the vscode sources,
# so the npm dependency can be pointed at them (see patches/22-osproxy-use-custom-lib.patch).
#
# Usage: ./build/linux/install_osproxy.sh <destination-dir>

DEST="${1:-}"

if [[ -z "${DEST}" ]]; then
  echo "Usage: $0 <destination-dir>" >&2
  exit 2
fi

OSPROXY_REPOSITORY="${OSPROXY_REPOSITORY:-dotshiki/os-proxy-resolver}"
OSPROXY_TAG="${OSPROXY_TAG:-0.4.0-265898}"

# sha256 of the tarballs built with cargo-zigbuild (glibc 2.28)
OSPROXY_TARBALLS=(
  "vscodium-os-proxy-resolver-0.4.0-265898.tgz 92c7ead4913e853b9173262d3ed9a82f252d590b32c857c6777ce41b536d20f8"
  "vscodium-os-proxy-resolver-linux-x64-gnu-0.4.0-265898.tgz 53a81338bee910089172d75248acc9ff03c822b52ac48afe1d4805e0f2103669"
  "vscodium-os-proxy-resolver-linux-arm64-gnu-0.4.0-265898.tgz 8ecaf1128512cdf7c01e7798385dc0748e67f8b347ff06f6426c223f7ae53513"
)

mkdir -p "${DEST}"

for entry in "${OSPROXY_TARBALLS[@]}"; do
  name="${entry%% *}"
  sha256="${entry##* }"

  curl --retry 12 --retry-delay 30 -sSL \
    "https://github.com/${OSPROXY_REPOSITORY}/releases/download/${OSPROXY_TAG}/${name}" \
    -o "${DEST}/${name}"

  echo "${sha256}  ${DEST}/${name}" | sha256sum -c -
done
