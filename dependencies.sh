#!/bin/sh

#Project dependencies file
#Final authority on what's required to fully build the project

# byond version
export BYOND_MAJOR=516
export BYOND_MINOR=1689

#rust_g git tag
export RUST_G_VERSION=6.2.0
export RUST_G_URL="https://github.com/tgstation/rust-g/archive/refs/tags/${RUST_G_VERSION}.tar.gz"
export RUST_G_TARBALL="rust-g-${RUST_G_VERSION}.tar.gz"

#node version
export NODE_VERSION_LTS=24.16.0
export NODE_VERSION_COMPAT=24.16.0

# SpacemanDMM git tag
export SPACEMAN_DMM_VERSION=suite-1.11

# Python version for mapmerge and other tools
export PYTHON_VERSION=3.14.10

# Extools git tag
export EXTOOLS_VERSION=v0.0.7

