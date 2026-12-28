#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
VERSION="${VERSION:-1.0.0}"
ARCH="$(dpkg --print-architecture)"
ROOT="$(pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
STAGE="$WORK/stage"

make clean
make
make install DESTDIR="$STAGE" PREFIX=/usr
strip "$STAGE/usr/bin/QSKeyboard"
mv "$STAGE/usr/share/doc/qskeyboard/LICENSE" "$STAGE/usr/share/doc/qskeyboard/copyright"

mkdir -p "$WORK/debian" "$STAGE/DEBIAN" "$ROOT/dist"
printf 'Source: qskeyboard\n\nPackage: qskeyboard\nArchitecture: any\n' > "$WORK/debian/control"
DEPS="$(cd "$WORK" && dpkg-shlibdeps -O stage/usr/bin/QSKeyboard | sed -n 's/^shlibs:Depends=//p')"

cat > "$STAGE/DEBIAN/control" <<CTL
Package: qskeyboard
Version: $VERSION
Architecture: $ARCH
Maintainer: QSBSD <quardinimus@gmail.com>
Homepage: https://github.com/QSBSD/QSKeyboard
Depends: $DEPS
Section: x11
Priority: optional
Description: On-screen keyboard for X11
CTL

chmod -R u=rwX,go=rX "$STAGE"
dpkg-deb --root-owner-group --build "$STAGE" "$ROOT/dist/qskeyboard_${VERSION}_${ARCH}.deb"
cp "$STAGE/usr/bin/QSKeyboard" "$ROOT/dist/QSKeyboard-linux-$ARCH"
