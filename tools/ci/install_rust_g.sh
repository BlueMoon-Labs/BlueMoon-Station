#!/usr/bin/env bash
set -euo pipefail

source dependencies.sh

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
mkdir -p ~/.byond/bin
build_dir="$(mktemp -d)"
trap 'rm -rf "$build_dir"' EXIT

sudo dpkg --add-architecture i386
sudo apt-get update
sudo apt-get install -y gcc-multilib pkg-config:i386 libssl-dev:i386

git clone --quiet --depth 1 --branch "$RUST_G_VERSION" https://github.com/tgstation/rust-g.git "$build_dir/rust-g"
actual_commit="$(git -C "$build_dir/rust-g" rev-parse HEAD)"
if [[ "$actual_commit" != "$RUST_G_COMMIT" ]]; then
	echo "::error::rust-g $RUST_G_VERSION points to $actual_commit, expected $RUST_G_COMMIT (dependencies.sh)."
	exit 1
fi
git -C "$build_dir/rust-g" apply --check "$repo_root/tools/rust_g/explosion.patch"
git -C "$build_dir/rust-g" apply "$repo_root/tools/rust_g/explosion.patch"
rustup toolchain install "$RUST_G_TOOLCHAIN_VERSION" --profile minimal
rustup target add i686-unknown-linux-gnu --toolchain "$RUST_G_TOOLCHAIN_VERSION"
cd "$build_dir/rust-g"
rustup run "$RUST_G_TOOLCHAIN_VERSION" cargo update --package ammonia --precise 4.2.5
rustup run "$RUST_G_TOOLCHAIN_VERSION" cargo update --package url --precise 2.5.9
env PKG_CONFIG_ALLOW_CROSS=1 rustup run "$RUST_G_TOOLCHAIN_VERSION" cargo build --release --target i686-unknown-linux-gnu
install -m 755 target/i686-unknown-linux-gnu/release/librust_g.so ~/.byond/bin/librust_g.so
ldd ~/.byond/bin/librust_g.so
