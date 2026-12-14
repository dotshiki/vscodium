#!/usr/bin/env bash

set -e

# Verifies that the glibc version requirements of the CLI binary do not exceed
# the maximum supported by the build targets (2.28 on x64 and arm64, built with
# cargo-zigbuild, see ../build_cli.sh and install_zig.sh).
#
# Usage: EXPECTED_GLIBC_VERSION=2.28 SEARCH_PATH=... ./build/linux/verify_cli_glibc.sh

MAX_SUPPORTED="${EXPECTED_GLIBC_VERSION:-2.28}"

if [[ ! -f "${SEARCH_PATH}" ]]; then
  echo "Error: ${SEARCH_PATH} not found"
  exit 1
fi

GLIBC_VERSION="0.0.0"

while IFS= read -r LINE; do
  VERSION=${LINE#*GLIBC_}

  if [[ $( printf "%s\n%s" "${VERSION}" "${GLIBC_VERSION}" | sort -V | tail -n1 ) == "${VERSION}" ]]; then
    GLIBC_VERSION="${VERSION}"
  fi
done < <( readelf -V "${SEARCH_PATH}" | grep -o "GLIBC_[0-9.]*" )

if [[ $( printf "%s\n%s" "${MAX_SUPPORTED}" "${GLIBC_VERSION}" | sort -V | tail -n1 ) == "${MAX_SUPPORTED}" ]]; then
  echo "File ${SEARCH_PATH} has glibc dependency ${GLIBC_VERSION} <= ${MAX_SUPPORTED}"
else
  echo "Error: File ${SEARCH_PATH} has glibc dependency ${GLIBC_VERSION} > ${MAX_SUPPORTED}"
  exit 1
fi
