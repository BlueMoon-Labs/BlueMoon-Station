#!/usr/bin/env bash
set -euo pipefail

source dependencies.sh

mkdir -p ~/.byond/bin
build_dir="$(mktemp -d)"
trap 'rm -rf "$build_dir"' EXIT

sudo dpkg --add-architecture i386
sudo apt-get update
sudo apt-get install -y gcc-multilib pkg-config:i386 libssl-dev:i386

git clone --quiet --depth 1 --branch "$RUST_G_VERSION" https://github.com/tgstation/rust-g.git "$build_dir/rust-g"
rustup target add i686-unknown-linux-gnu
cd "$build_dir/rust-g"
cargo update --package ammonia --precise 4.2.5
cargo update --package url --precise 2.5.9
env PKG_CONFIG_ALLOW_CROSS=1 cargo build --release --target i686-unknown-linux-gnu
install -m 755 target/i686-unknown-linux-gnu/release/librust_g.so ~/.byond/bin/librust_g.so
ldd ~/.byond/bin/librust_g.so
