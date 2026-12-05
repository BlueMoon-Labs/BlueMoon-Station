#!/bin/sh
# джубокс метадата для линукса.
set -e

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/../.." && pwd)
cd "$ROOT"

if [ -x tools/bootstrap/python ]; then
	tools/bootstrap/python tools/jukebox_metadata/analyzer.py --update "$@"
else
	python3 tools/jukebox_metadata/analyzer.py --update "$@"
fi
