#!/bin/sh

#Project dependencies file
#Final authority on what's required to fully build the project

# byond version
export BYOND_MAJOR=516
export BYOND_MINOR=1693
export BYOND_LINUX_SHA256=29923ebc88029666d30eda1f8b09eb1ee25b0734aa958b1c0a96c78444772cb9

#rust_g git tag
export RUST_G_VERSION=7.1.0
# Commit of the tag above; tags can be moved, the build refuses any other commit.
export RUST_G_COMMIT=fed92eba88fcc02e050c5bcfafeb156405e12c55
export RUST_G_TOOLCHAIN_VERSION=1.93.1
export RUST_G_URL="https://github.com/tgstation/rust-g/archive/refs/tags/${RUST_G_VERSION}.tar.gz"
export RUST_G_TARBALL="rust-g-${RUST_G_VERSION}.tar.gz"
# SHA-256 of the official rust_g.dll release asset, used by the Windows build.
export RUST_G_DLL_SHA256=a28404dae18f77ab91ec3408c9584871d576bd62c72a982412cb0acc3763c0bb

#node version
export NODE_VERSION_LTS=24.23.0
export NODE_VERSION_COMPAT=24.23.0

# SpacemanDMM git tag
export SPACEMAN_DMM_VERSION=suite-1.12

# Python version for mapmerge and other tools
export PYTHON_VERSION=3.14.10

# Extools git tag
export EXTOOLS_VERSION=v0.0.7

