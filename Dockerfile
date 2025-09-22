# Step 1: Build and install crosstool-ng
FROM ubuntu:latest AS crosstool-ng

RUN apt-get update && apt-get install -y \
    autoconf \
    automake \
    bison \
    bzip2 \
    curl \
    flex \
    g++ \
    gawk \
    gcc \
    git \
    gperf \
    help2man \
    libncurses5-dev \
    libstdc++6 \
    libtool \
    libtool-bin \
    make \
    meson \
    ninja-build \
    patch \
    python3-dev \
    rsync \
    texinfo \
    unzip \
    wget \
    xz-utils

USER ubuntu
WORKDIR /opt/crosstool-ng/.build

ARG CTNG_VERSION=1.28.0
ARG CTNG_URL=https://github.com/crosstool-ng/crosstool-ng/releases/download/crosstool-ng-${CTNG_VERSION}/crosstool-ng-${CTNG_VERSION}.tar.xz

RUN wget "${CTNG_URL}" \
    && tar xf crosstool-ng-${CTNG_VERSION}.tar.xz \
    && cd crosstool-ng-${CTNG_VERSION} \
    && ./configure --prefix=/opt/crosstool-ng \
    && make -j$(nproc) \
    && make install \
    && rm -rf .build


# Step 2: Use crosstool-ng to build the toolchain
FROM crosstool-ng AS toolchain-builder

USER ubuntu
WORKDIR /opt/mazda-toolchain/.build

ARG LINUX_IMX_VERSION=rel_imx_3.0.35_4.1.0_ga_caf
ARG LINUX_IMX_URL=https://github.com/nxp-imx/linux-imx/archive/refs/tags/${LINUX_IMX_VERSION}.tar.gz

RUN wget "${LINUX_IMX_URL}" \
    && tar xf "${LINUX_IMX_VERSION}.tar.gz" \
    && mv "linux-imx-${LINUX_IMX_VERSION}" linux-imx \
    && rm "${LINUX_IMX_VERSION}.tar.gz"

COPY .config .config

RUN /opt/crosstool-ng/bin/ct-ng build \
    && rm -rf .build


# Step 3: Copy the built toolchain and apply any final modifications
FROM ubuntu:latest AS publish

COPY --from=toolchain-builder \
  /opt/mazda-toolchain/.build/x-tools/arm-cortexa9_neon-linux-musleabihf/ \
  /opt/mazda-toolchain

RUN <<ABC
    chmod u+w /opt/mazda-toolchain/toolchain.cmake

    cat >> /opt/mazda-toolchain/toolchain.cmake <<EOF

# look for toolchain files in non-standard paths to avoid rootfs modification
set(CMAKE_EXE_LINKER_FLAGS "${CMAKE_EXE_LINKER_FLAGS} -Wl,-rpath,/mnt/sd_nav/tweaks/lib-sysroot")
set(CMAKE_EXE_LINKER_FLAGS "${CMAKE_EXE_LINKER_FLAGS} -Wl,--dynamic-linker=/mnt/sd_nav/tweaks/lib-sysroot/ld-musl-armhf.so.1")
EOF

    chmod u-w /opt/mazda-toolchain/toolchain.cmake
ABC
