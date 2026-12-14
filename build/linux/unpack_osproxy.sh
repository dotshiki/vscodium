#!/usr/bin/env bash

set -ex

# Unpacks the os-proxy-resolver tarball for the architecture being built into
# node_modules, so the vscode build does not fall back to `npm pack` and pull
# the npm registry build, which still requires a newer glibc than the rest of
# the Linux client (see install_osproxy.sh and
# patches/23-osproxy-use-local-tgz.patch).
#
# Usage: ./build/linux/unpack_osproxy.sh <osproxy-dir>
#
# The vscode build only materializes a platform package when it is missing
# (build/lib/npmPackage.ts), and `npm ci` only installs the packages that match
# the build host's arch, so on a cross built arch the target package is missing.

OSPROXY_DIR="${1:-}"

if [[ -z "${OSPROXY_DIR}" ]]; then
  echo "Usage: $0 <osproxy-dir>" >&2
  exit 2
fi

case "${VSCODE_ARCH}" in
  x64) OSPROXY_PLATFORM="linux-x64-gnu" ;;
  arm64) OSPROXY_PLATFORM="linux-arm64-gnu" ;;
  *) exit 0 ;;
esac

TARBALL="${OSPROXY_DIR}/vscodium-os-proxy-resolver-${OSPROXY_PLATFORM}-0.4.0-265898.tgz"

if [[ ! -f "${TARBALL}" ]]; then
  echo "Error: ${TARBALL} not found" >&2
  exit 1
fi

TARGET_DIR="node_modules/@vscodium/os-proxy-resolver-${OSPROXY_PLATFORM}"

rm -rf "${TARGET_DIR}"
mkdir -p "${TARGET_DIR}"

tar xzf "${TARBALL}" -C "${TARGET_DIR}" --strip-components=1

ls -l "${TARGET_DIR}"
