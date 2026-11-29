FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Ubuntu 22.04 is used on purpose: it provides the glibc 2.35 baseline that
# the Linux release already targets. The XCB packages are copied into the
# AppImage so Qt does not depend on the host's libxcb-cursor0.
RUN apt-get update && apt-get install -y --no-install-recommends \
        binutils \
        ca-certificates \
        curl \
        file \
        libb2-1 \
        libdbus-1-3 \
        libdouble-conversion3 \
        libegl1 \
        libfontconfig1 \
        libfreetype6 \
        libgl1 \
        libglib2.0-0 \
        libmagic1 \
        libpython3.10 \
        libpcre2-8-0 \
        libx11-xcb1 \
        libxcb-cursor0 \
        libxcb-icccm4 \
        libxcb-image0 \
        libxcb-keysyms1 \
        libxcb-randr0 \
        libxcb-render-util0 \
        libxcb-render0 \
        libxcb-shape0 \
        libxcb-shm0 \
        libxcb-sync1 \
        libxcb-util1 \
        libxcb-xfixes0 \
        libxcb-xinerama0 \
        libxcb-xkb1 \
        libxcb1 \
        libxkbcommon-x11-0 \
        libzstd1 \
        python3 \
        python3-pip \
        python3-venv \
        xvfb \
    && rm -rf /var/lib/apt/lists/*

# uv provides a portable CPython 3.14 toolchain without raising the glibc
# baseline of the image. The application venv is created by the build script.
RUN curl -LsSf https://astral.sh/uv/install.sh | env UV_INSTALL_DIR=/usr/local/bin sh

WORKDIR /work
