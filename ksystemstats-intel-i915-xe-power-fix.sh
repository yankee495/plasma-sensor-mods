#!/usr/bin/env bash
# ==============================================================================
# AUTOMATIC ksystemstats DG2 POWER PATCHER & BUILDER FOR CACHYOS / ARCH
# ==============================================================================
set -e # Exit immediately if any command fails

#TARGET_DIR="/mnt/18TBHD1/ksystemstats-newest"
#PATCH_I915="/mnt/18TBHD1/ksystemstats-i915-power.patch"
#PATCH_XE="/mnt/18TBHD1/ksystemstats-xe-power.patch"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="$SCRIPT_DIR/ksystemstats-newest"
PATCH_I915="$SCRIPT_DIR/ksystemstats-i915-power.patch"
PATCH_XE="$SCRIPT_DIR/ksystemstats-xe-power.patch"

echo "🧹 Cleaning and preparing target directory..."
rm -rf "$TARGET_DIR"
mkdir -p "$TARGET_DIR"
cd "$TARGET_DIR"

echo "📦 Cloning official packages..."
git clone https://gitlab.archlinux.org/archlinux/packaging/packages/ksystemstats.git

echo "🔧 Auto-modifying PKGBUILD to inject version bump and patch instructions..."
cd "$TARGET_DIR/ksystemstats"

# Copy both patches directly next to the PKGBUILD inside the cloned directory
echo "🗂️ Copying custom i915 and Xe power patches into build workspace..."
cp "$PATCH_I915" ./ksystemstats-i915-power.patch
cp "$PATCH_XE" ./ksystemstats-xe-power.patch

# 1. Update pkgrel versioning from 1 to 1.1 to register as a local upgrade
sed -i 's/^pkgrel=.*/&.1/' PKGBUILD

# 2. Safely inject both patches into the source array without colliding quotes
sed -i "s|source=(|source=('ksystemstats-i915-power.patch' 'ksystemstats-xe-power.patch' |" PKGBUILD

# 3. Inject two SKIP values cleanly directly inside the checksum brackets
sed -i "s|sha256sums=(|sha256sums=('SKIP' 'SKIP' |" PKGBUILD
sed -i "s|b2sums=(|b2sums=('SKIP' 'SKIP' |" PKGBUILD

# 4. Inject the prepare() function block applying both patches right before build()
sed -i '/build() {/i \
prepare() {\
    cd "$pkgname-$pkgver"\
    patch -p1 -i "$srcdir/ksystemstats-i915-power.patch"\
    patch -p1 -i "$srcdir/ksystemstats-xe-power.patch"\
}\
' PKGBUILD

echo "🚀 Compiling with all CPU cores and installing the fixed package..."
MAKEFLAGS="-j$(nproc)" makepkg --skippgpcheck --syncdeps --install --noconfirm

echo "🔄 Restarting plasma-ksystemstats background daemon..."
systemctl --user restart plasma-ksystemstats.service

echo "✅ Success! Custom ksystemstats for i915 and Xe has been compiled, installed, and restarted."
