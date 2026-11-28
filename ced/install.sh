#!/bin/sh
set -eu

case "$(uname -s)" in
    Darwin|Linux) ;;
    *)
        printf '%s\n' 'This installer supports macOS and Linux.' >&2
        exit 1
        ;;
esac

for tool in git make cmake perl; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        printf 'Required command not found: %s\n' "$tool" >&2
        exit 1
    fi
done

prefix=${PREFIX:-"$HOME/.local"}
appdir=${APPDIR:-"$HOME/Applications"}
staging_root=${DESTDIR:-}

require_absolute_path() {
    case "$2" in
        /*) ;;
        *)
            printf '%s must be an absolute path.\n' "$1" >&2
            exit 1
            ;;
    esac
}

require_absolute_path PREFIX "$prefix"
require_absolute_path APPDIR "$appdir"
if [ -n "$staging_root" ]; then
    require_absolute_path DESTDIR "$staging_root"
fi

workdir=$(mktemp -d "${TMPDIR:-/tmp}/ced-install.XXXXXXXX")
trap 'rm -rf "$workdir"' EXIT
trap 'exit 1' HUP INT TERM

git clone --depth 1 --recurse-submodules https://github.com/viniciusfonseca/ced.git "$workdir/ced"
make -C "$workdir/ced" install "PREFIX=$prefix" "APPDIR=$appdir" "DESTDIR=$staging_root"

printf 'Installed %s\n' "$staging_root$prefix/bin/ced"
