#!/usr/bin/env bash
# Stages racrail via `make install` and builds portable Linux packages in dist/.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(grep '^RACRAIL_VERSION=' "$REPO_ROOT/bin/racrail" | cut -d'"' -f2)"
DIST_DIR="$REPO_ROOT/dist"
STAGE_DIR="$DIST_DIR/stage"

rm -rf "$STAGE_DIR"
mkdir -p "$DIST_DIR"

make -C "$REPO_ROOT" install DESTDIR="$STAGE_DIR" PREFIX="/usr"

# 1. Portable Linux tarball (always built)
TARBALL="$DIST_DIR/racrail-${VERSION}-linux-any.tar.gz"
tar -C "$STAGE_DIR" -czf "$TARBALL" usr
echo "built    $TARBALL"

# 2. Native .deb and .rpm via nfpm if available
if command -v nfpm >/dev/null 2>&1; then
  (cd "$REPO_ROOT" && nfpm package --config packaging/nfpm.yaml --packager deb --target "$DIST_DIR/")
  (cd "$REPO_ROOT" && nfpm package --config packaging/nfpm.yaml --packager rpm --target "$DIST_DIR/")
  echo "built    .deb and .rpm packages in $DIST_DIR/"
elif command -v dpkg-deb >/dev/null 2>&1; then
  DEB_ROOT="$DIST_DIR/deb-build"
  rm -rf "$DEB_ROOT"
  mkdir -p "$DEB_ROOT/DEBIAN"
  cp -a "$STAGE_DIR/usr" "$DEB_ROOT/usr"
  cat > "$DEB_ROOT/DEBIAN/control" <<EOF
Package: racrail
Version: ${VERSION}
Section: devel
Priority: optional
Architecture: all
Depends: bash, python3, git
Maintainer: Radhofan
Description: Zero-touch Trust-Pyramid AI coding workflow CLI and skill bundle
 Runs all workflow skills, rules, workspaces, and security scanners externally
 with zero tracked or untracked files in target repositories.
EOF
  DEB_OUT="$DIST_DIR/racrail_${VERSION}_all.deb"
  dpkg-deb --build --root-owner-group "$DEB_ROOT" "$DEB_OUT" >/dev/null
  rm -rf "$DEB_ROOT"
  echo "built    $DEB_OUT"
else
  echo "note     install 'nfpm' or 'dpkg-deb' to also build .deb/.rpm packages; Arch users can run 'makepkg -si' in packaging/"
fi
