#!/usr/bin/env bash

set -ex

sudo apt-get update -y

sudo apt-get install -y libkrb5-dev

if [[ "${VSCODE_ARCH}" == "arm64" ]]; then
  sudo apt-get install -y gcc-aarch64-linux-gnu g++-aarch64-linux-gnu crossbuild-essential-arm64
fi

if [[ "${VSCODE_ARCH}" == "x64" || "${VSCODE_ARCH}" == "arm64" ]]; then
  # zig for building the CLI with a glibc 2.28 floor; cargo-zigbuild is
  # installed afterwards, when the rust toolchain is available (see
  # .github/workflows/*-linux.yml)
  ./build/linux/install_zig.sh
fi
