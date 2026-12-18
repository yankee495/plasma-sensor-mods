#!/usr/bin/env bash
# ==============================================================================
# AUTOMATIC libksysguard PRECISION PATCHER & BUILDER FOR CACHYOS / ARCH
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="$SCRIPT_DIR/libksysguard-newest"
PATCH_NAME="libksysguard-precision-with-rpm.patch"
MASTER_PATCH="$SCRIPT_DIR/$PATCH_NAME"

if [[ ! -f "$MASTER_PATCH" ]]; then
    echo "❌ Error: Patch file not found at $MASTER_PATCH"
    exit 1
fi

echo "🧹 Cleaning and preparing target directory..."
rm -rf "$TARGET_DIR"
mkdir -p "$TARGET_DIR"
cd "$TARGET_DIR"

echo "📦 Cloning fresh, official package blueprints..."
git clone https://gitlab.archlinux.org/archlinux/packaging/packages/libksysguard.git
cd "$TARGET_DIR/libksysguard"

echo "🗂️ Copying custom precision patch into build workspace..."
cp "$MASTER_PATCH" "./$PATCH_NAME"

echo "🔧 Auto-modifying PKGBUILD to inject version bump and patch instructions..."
# 1. Bump pkgrel (e.g., 1 -> 1.1) so pacman recognizes it as newer than stock
sed -i 's/^pkgrel=.*/&.1/' PKGBUILD

# 2. Inject patch into source and checksum arrays
sed -i "s|source=(|source=('$PATCH_NAME' |" PKGBUILD
sed -i "s|sha256sums=(|sha256sums=('SKIP' |" PKGBUILD
sed -i "s|b2sums=(|b2sums=('SKIP' |" PKGBUILD

# 3. Inject patch step (into existing prepare() if present, or create prepare() before build())
if grep -q '^prepare()' PKGBUILD; then
    sed -i "/^prepare()/a \    patch -d \"\$pkgname-\$pkgver\" -p1 -i \"\$srcdir/$PATCH_NAME\"" PKGBUILD
else
    sed -i "/^build()/i prepare() {\n    patch -d \"\$pkgname-\$pkgver\" -p1 -i \"\$srcdir/$PATCH_NAME\"\n}\n" PKGBUILD
fi

echo "🚀 Compiling with all CPU cores and installing the fixed package..."
MAKEFLAGS="-j$(nproc)" makepkg --skippgpcheck --syncdeps --install --noconfirm

echo "✅ Success! Custom libksysguard has been compiled and installed."
echo "NOTICE: If an update overwrites this modification you'll need to run this script again."
echo "TIP: Log out/in or run 'systemctl --user restart plasma-plasmashell.service' to load the updated library."
