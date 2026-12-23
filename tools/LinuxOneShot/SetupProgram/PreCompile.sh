#!/bin/bash

# REPO MAINTAINERS: KEEP CHANGES TO THIS IN SYNC WITH /tools/tgs4_scripts/PreCompile.sh

set -e
# This script handles database credentials. Disable tracing even when invoked
# with bash -x so passwords never become part of the TGS deployment log.
set +x

#load dep exports
#need to switch to game dir for Dockerfile weirdness
original_dir=$PWD
cd "$1"
. dependencies.sh
cd "$original_dir"

#find out what we have (+e is important for this)
set +e
has_git="$(command -v git)"
has_cargo="$(command -v cargo)"
has_sudo="$(command -v sudo)"
has_grep="$(command -v grep)"
DATABASE_EXISTS="$(MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysqlshow --host mariadb --port 3306 --user=root ss13_db | grep -v Wildcard | grep -o ss13_db)"
set -e

# install cargo if needful
if ! [ -x "$has_cargo" ]; then
	echo "Installing rust..."
	curl https://sh.rustup.rs -sSf | sh -s -- -y --default-host i686-unknown-linux-gnu
	. ~/.profile
	export PATH="/usr/local/.cargo/bin:$PATH"
fi

if ! command -v rustup >/dev/null 2>&1; then
	echo "Installing rustup..."
	curl https://sh.rustup.rs -sSf | sh -s -- -y --default-host i686-unknown-linux-gnu
	export PATH="$HOME/.cargo/bin:/usr/local/.cargo/bin:$PATH"
fi

# rust-g 7.1.0 requires Rust 1.93.1; existing TGS installs may have an older
# toolchain that would otherwise fail only when compiling the updated library.
rustup toolchain install "$RUST_G_TOOLCHAIN_VERSION" --profile minimal
rustup target add i686-unknown-linux-gnu --toolchain "$RUST_G_TOOLCHAIN_VERSION"

# apt packages, libssl needed by rust-g but not included in TGS barebones install
if ! { [ -x "$has_git" ] && [ -x "$has_grep" ] && [ -f "/usr/lib/i386-linux-gnu/libssl.so" ] && [ -f "/usr/bin/mysql" ] && [ -d "/usr/include/mysql" ]; }; then
	echo "Installing apt dependencies..."
	if ! [ -x "$has_sudo" ]; then
		dpkg --add-architecture i386
		apt-get update
		apt-get install -y git libssl-dev:i386 grep mysql-client lib32z1 pkg-config libssl-dev
		rm -rf /var/lib/apt/lists/*
	else
		sudo dpkg --add-architecture i386
		sudo apt-get update
		sudo apt-get install -y git libssl-dev:i386 grep mysql-client lib32z1 pkg-config libssl-dev
		sudo rm -rf /var/lib/apt/lists/*
	fi
fi

#update rust-g
if [ ! -d "rust-g" ]; then
	echo "Cloning rust-g..."
	git clone https://github.com/tgstation/rust-g
else
	echo "Fetching rust-g..."
	cd rust-g
	git fetch
	cd ..
fi

echo "Deploying rust-g..."
cd rust-g
# Previous cargo update commands leave generated changes in this checkout.
git restore --source=HEAD -- Cargo.lock
# Check out the pinned commit, not the tag: a moved tag must not change what gets built.
git checkout -f --detach "$RUST_G_COMMIT"
if [ "$(git rev-parse HEAD)" != "$RUST_G_COMMIT" ]; then
	echo "rust-g checkout is not the pinned commit $RUST_G_COMMIT, refusing to build"
	exit 1
fi
rm -f src/explosion.rs src/lighting.rs
git apply --check "$1/tools/rust_g/explosion.patch"
git apply "$1/tools/rust_g/explosion.patch"
rustup run "$RUST_G_TOOLCHAIN_VERSION" cargo update --package ammonia --precise 4.2.5
rustup run "$RUST_G_TOOLCHAIN_VERSION" cargo update --package url --precise 2.5.9
env PKG_CONFIG_ALLOW_CROSS=1 rustup run "$RUST_G_TOOLCHAIN_VERSION" cargo build --release --target=i686-unknown-linux-gnu
mv target/i686-unknown-linux-gnu/release/librust_g.so "$1/librust_g.so"
cd ..

# compile tgui
echo "Compiling tgui..."
cd "$1"
chmod +x tools/bootstrap/node  # Workaround for https://github.com/tgstation/tgstation-server/issues/1167
env TG_BOOTSTRAP_CACHE="$original_dir" TG_BOOTSTRAP_NODE_LINUX=1 TG_BUILD_TGS_MODE=1 tools/bootstrap/node tools/build/build.js
cd "$original_dir"

if [ ! -d "../GameStaticFiles/config" ]; then
	echo "Creating initial config..."
	cp -r "$1/config" "../GameStaticFiles/config"
	# BlueMoon loads entries/dbconfig.txt through config.txt.
	db_config_file="../GameStaticFiles/config/entries/dbconfig.txt"
	if [ ! -d "../GameStaticFiles/config/entries" ]; then
		db_config_file="../GameStaticFiles/config/dbconfig.txt"
	fi
	# Restrict the credential file without changing permissions of other config.
	if [ -f "$db_config_file" ]; then
		chmod 600 "$db_config_file"
	fi
	(umask 077; printf 'SQL_ENABLED\nFEEDBACK_TABLEPREFIX SS13_\nADDRESS mariadb\nPORT 3306\nFEEDBACK_DATABASE ss13_db\nFEEDBACK_LOGIN root\nFEEDBACK_PASSWORD %s\nASYNC_QUERY_TIMEOUT 10\nBLOCKING_QUERY_TIMEOUT 5\nBSQL_THREAD_LIMIT 50\n' "$MYSQL_ROOT_PASSWORD" > "$db_config_file")
	chmod 600 "$db_config_file"
	echo "$TGS_ADMIN_CKEY = Host" > "../GameStaticFiles/config/admins.txt"
fi

if [ "$DATABASE_EXISTS" != "ss13_db" ]; then
	echo "Creating initial SS13 database..."
    MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -u root -h mariadb -P 3306 -e 'CREATE DATABASE IF NOT EXISTS ss13_db;'
	cat "$1/$TGS_PREFIXED_SCHEMA_FILE"
    MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -u root -h mariadb -P 3306 ss13_db < "$1/$TGS_PREFIXED_SCHEMA_FILE"
    # Current schemas seed their own revision. Retain compatibility with older ones.
    MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -u root -h mariadb -P 3306 ss13_db -e "INSERT INTO \`SS13_schema_revision\` (\`major\`, \`minor\`) SELECT $TGS_SCHEMA_MAJOR_VERSION, $TGS_SCHEMA_MINOR_VERSION WHERE NOT EXISTS (SELECT 1 FROM \`SS13_schema_revision\`)"
fi

# compile tgui
echo "Compiling tgui..."
cd "$1"
chmod +x tools/bootstrap/node  # Workaround for https://github.com/tgstation/tgstation-server/issues/1167
chmod +x tgui/bin/tgui
env TG_BOOTSTRAP_CACHE="$original_dir" TG_BOOTSTRAP_NODE_LINUX=1 TG_BUILD_TGS_MODE=1 tools/bootstrap/node tools/build/build.js
