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

FROM ubuntu:latest AS publish

COPY --from=toolchain-builder /opt/mazda-toolchain/.build/x-tools/arm-cortexa9_neon-linux-musleabihf/ /opt/mazda-toolchain
