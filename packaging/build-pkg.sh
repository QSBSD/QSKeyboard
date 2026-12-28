#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
VERSION="${VERSION:-1.0.0}"
ROOT="$(pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
STAGE="$WORK/stage"

make clean
make
make install DESTDIR="$STAGE" PREFIX=/usr/local
strip "$STAGE/usr/local/bin/QSKeyboard"

dep() {
    printf '  %s: {origin: "%s", version: "%s"}\n' "$1" "$(pkg query %o "$1")" "$(pkg query %v "$1")"
}

{
    cat <<MAN
name: qskeyboard
version: "$VERSION"
origin: x11/qskeyboard
comment: "On-screen keyboard for X11"
desc: "On-screen keyboard for X11"
maintainer: "quardinimus@gmail.com"
www: "https://github.com/QSBSD/QSKeyboard"
prefix: /usr/local
licenselogic: single
licenses: [BSD2CLAUSE]
deps: {
MAN
    dep gtk3
    dep libXi
    dep libXtst
    dep libX11
    echo '}'
} > "$WORK/+MANIFEST"

cat > "$WORK/plist" <<PL
bin/QSKeyboard
share/applications/qskeyboard.desktop
share/doc/qskeyboard/LICENSE
PL

mkdir -p "$ROOT/dist"
pkg create -M "$WORK/+MANIFEST" -p "$WORK/plist" -r "$STAGE" -o "$ROOT/dist"
cp "$STAGE/usr/local/bin/QSKeyboard" "$ROOT/dist/QSKeyboard-freebsd-$(uname -p)"
