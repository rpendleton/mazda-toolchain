docker pull --platform linux/arm64 cr.rp.dev/mazda-dev:latest
docker run --rm --platform linux/arm64 -v $PWD:/output cr.rp.dev/mazda-dev:latest tar -cJf /output/mazda-toolchain-arm64.tar.xz -C /opt /opt/mazda-toolchain

docker pull --platform linux/amd64 cr.rp.dev/mazda-dev:latest
docker run --rm --platform linux/amd64 -v $PWD:/output cr.rp.dev/mazda-dev:latest tar -cJf /output/mazda-toolchain-amd64.tar.xz -C /opt /opt/mazda-toolchain
