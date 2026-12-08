#!/bin/bash
repo_root="$(dirname "$(readlink -f "$0")")"
cd "$repo_root"

# Older sudo builds may have left this generated input owned by root. Repair
# only that file once so normal builds can continue without elevated privileges.
node_path_file="$repo_root/tools/loadout_crypto/node_path.txt"
if [ -e "$node_path_file" ] && [ ! -w "$node_path_file" ]; then
	if ! command -v sudo >/dev/null 2>&1; then
		echo "Cannot write $node_path_file. Run: sudo chown $(id -u):$(id -g) '$node_path_file'" >&2
		exit 1
	fi
	sudo chown -- "$(id -u):$(id -g)" "$node_path_file"
fi

cd ./tools/build
bash ./build
