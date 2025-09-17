#!/bin/bash -e

# Detect architecture
ARCH=$(uname -m)
case $ARCH in
    x86_64)
        TOOLCHAIN_FILE="mazda-toolchain-amd64.tar.xz"
        ;;
    aarch64)
        TOOLCHAIN_FILE="mazda-toolchain-arm64.tar.xz"
        ;;
    arm64)
        TOOLCHAIN_FILE="mazda-toolchain-arm64.tar.xz"
        ;;
    *)
        echo "Unsupported architecture: $ARCH"
        exit 1
        ;;
esac

echo "Installing Mazda toolchain for $ARCH..."

mkdir -p /opt/mazda-toolchain
tar -xf "$TOOLCHAIN_FILE" -C /opt --strip-components=1

echo "Mazda toolchain installation complete!"
