#!/usr/bin/env bash

set -ex

# Installs zig and cargo-zigbuild so the Rust CLI can be built with a pinned
# glibc floor (see ../build_cli.sh). Zig is only needed on the architectures
# where cargo-zigbuild is used (x64 and arm64); other architectures fall back
# to the regular cross-gcc toolchain.
#
# The zig tarballs are statically linked, so they run on the old glibc of the
# build containers. cargo-zigbuild is built from source because the prebuilt
# cargo-zigbuild binaries require a newer glibc than the build containers have.

if [[ "$( uname -m )" != "x86_64" && "$( uname -m )" != "aarch64" && "$( uname -m )" != "arm64" ]]; then
  echo "Zig not required on $( uname -m ), skipping"
  exit 0
fi

if command -v zig > /dev/null 2>&1 && command -v cargo-zigbuild > /dev/null 2>&1; then
  echo "zig and cargo-zigbuild already installed, skipping"
  zig version
  cargo zigbuild --help > /dev/null
  exit 0
fi

ZIG_VERSION="0.17.1"

UNAME_ARCH=$( uname -m )

if [[ "${UNAME_ARCH}" == "x86_64" ]]; then
  ZIG_ARCH="x86_64"
  ZIG_SHA256="3581863e3cbcfd0fce0efc682ce7e9e93da96668a977791d356a26d2a7e9b17a"
elif [[ "${UNAME_ARCH}" == "aarch64" || "${UNAME_ARCH}" == "arm64" ]]; then
  ZIG_ARCH="aarch64"
  ZIG_SHA256="a1546d5646eb184437918d6635ca6b762a0e889eac09cef720ee7a1ed3fe7795"
else
  echo "Unsupported architecture ${UNAME_ARCH}"
  exit 1
fi

ZIG_FILE="zig-${ZIG_ARCH}-linux-${ZIG_VERSION}.tar.xz"

curl --retry 12 --retry-delay 30 -sSL "https://ziglang.org/download/${ZIG_VERSION}/${ZIG_FILE}" -o "${ZIG_FILE}"

echo "${ZIG_SHA256}  ${ZIG_FILE}" | sha256sum -c -

tar xf "${ZIG_FILE}"

# zig finds its std library relative to its own executable, so the whole
# directory has to be installed and only the binary gets linked into PATH
rm -rf /usr/local/lib/zig
mv "zig-${ZIG_ARCH}-linux-${ZIG_VERSION}" /usr/local/lib/zig
ln -sf /usr/local/lib/zig/zig /usr/local/bin/zig

rm -f "${ZIG_FILE}"

zig version

if ! command -v cargo > /dev/null 2>&1; then
  echo "cargo not available, skipping cargo-zigbuild installation"
  exit 0
fi

if command -v cargo-zigbuild > /dev/null 2>&1; then
  cargo zigbuild --help > /dev/null
  exit 0
fi

# the prebuilt cargo-zigbuild binaries require a newer glibc than the build
# containers have, so it is installed from source instead
#
# CARGO_TARGET_DIR is set to keep the compile artifacts out of the repo
CARGO_TARGET_DIR="${CARGO_TARGET_DIR:-$HOME/.cargo/cargo-zigbuild-target}"
export CARGO_TARGET_DIR

cargo install --locked cargo-zigbuild --version 0.25.0

cargo zigbuild --help > /dev/null
