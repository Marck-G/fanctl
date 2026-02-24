#!/bin/bash

# Fan Control System Packaging Script
# Creates packages for Arch, Debian, and RPM distributions

set -e

# Configuration
PACKAGE_NAME="fanctl"
VERSION="0.1.0"
MAINTAINER="Marck C.G. <marck@katalyst.tech>"
DESCRIPTION="ThinkPad fan control system with temperature-based speed management"
URL="https://github.com/marckcg/fanctl"

# Create build directory
BUILD_DIR="build"
mkdir -p "$BUILD_DIR"

# Build the binary
echo "Building fanctl binary..."
cargo build --release

# Create package structure
PACKAGE_ROOT="$BUILD_DIR/package-root"
rm -rf "$PACKAGE_ROOT"
mkdir -p "$PACKAGE_ROOT"

# Install files to package root
echo "Installing files to package root..."

# Binary
mkdir -p "$PACKAGE_ROOT/usr/bin"
cp "target/release/fanctl" "$PACKAGE_ROOT/usr/bin/"

# Configuration
mkdir -p "$PACKAGE_ROOT/etc"
cp "fanctl.conf" "$PACKAGE_ROOT/etc/"

# sytemd
mkdir -p "$PACKAGE_ROOT/usr/lib/systemd/system"
cp "fanctl.service" "$PACKAGE_ROOT/usr/lib/systemd/system/"

# Udev rules
mkdir -p "$PACKAGE_ROOT/usr/lib/udev/rules.d"
cp "99-fanctl.rules" "$PACKAGE_ROOT/usr/lib/udev/rules.d/"

# Documentation
mkdir -p "$PACKAGE_ROOT/usr/share/doc/fanctl"
cp "README.md" "$PACKAGE_ROOT/usr/share/doc/fanctl/"

# Create packages for different distributions
echo "Creating packages..."

# Arch Linux package
echo "Creating Arch Linux package..."
fpm -s dir -t pacman \
    -n "$PACKAGE_NAME" \
    -v "$VERSION" \
    -m "$MAINTAINER" \
    --description "$DESCRIPTION" \
    --url "$URL" \
    --license "MIT" \
    --depends "rust" \
    --depends "udev" \
    --after-install postinstall.sh \
    -C "$PACKAGE_ROOT" \
    -p "$BUILD_DIR" \
    usr/bin/fanctl \
    etc/fanctl.conf \
    usr/lib/udev/rules.d/99-fanctl.rules \
    usr/share/doc/fanctl/README.md \
    usr/lib/systemd/system/fanctl.service

# Debian package
echo "Creating Debian package..."
fpm -s dir -t deb \
    -n "$PACKAGE_NAME" \
    -v "$VERSION" \
    -m "$MAINTAINER" \
    --description "$DESCRIPTION" \
    --url "$URL" \
    --license "MIT" \
    --depends "udev" \
    --deb-systemd "$PACKAGE_ROOT/usr/lib/systemd/system/fanctl.service" \
    --deb-systemd-restart-after-upgrade \
    --after-install postinstall.sh \
    --prefix "/" \
    -C "$PACKAGE_ROOT" \
    -p "$BUILD_DIR/" \
    usr/bin/fanctl \
    etc/fanctl.conf \
    usr/lib/udev/rules.d/99-fanctl.rules \
    usr/share/doc/fanctl/README.md \
    usr/lib/systemd/system/fanctl.service

# RPM package
echo "Creating RPM package..."
fpm -s dir -t rpm \
    -n "$PACKAGE_NAME" \
    -v "$VERSION" \
    -m "$MAINTAINER" \
    --description "$DESCRIPTION" \
    --url "$URL" \
    --license "MIT" \
    --depends "udev" \
    --after-install postinstall.sh \
    -C "$PACKAGE_ROOT" \
    -p "$BUILD_DIR/" \
    usr/bin/fanctl \
    etc/fanctl.conf \
    usr/lib/udev/rules.d/99-fanctl.rules \
    usr/share/doc/fanctl/README.md \
    usr/lib/systemd/system/fanctl.service


echo "Package creation completed!"
echo "Packages available in: $BUILD_DIR"
ls -la "$BUILD_DIR/"

echo ""
echo "Installation instructions:"
echo "  Arch: sudo pacman -U $BUILD_DIR/fanctl-$VERSION-x86_64.pkg.tar.xz"
echo "  Debian: sudo dpkg -i $BUILD_DIR/fanctl_$VERSION_amd64.deb"
echo "  RPM: sudo rpm -ivh $BUILD_DIR/fanctl-$VERSION-x86_64.rpm"