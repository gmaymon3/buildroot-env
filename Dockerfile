FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV FORCE_UNSAFE_CONFIGURE=1
ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

# -----------------------------------------------------------------------------
# System dependencies (FIX: Perl/OpenSSL build issues included + picocom added)
# -----------------------------------------------------------------------------
RUN apt-get update && apt-get install -y \
    build-essential \
    bc \
    bison \
    flex \
    cpio \
    file \
    rsync \
    wget \
    curl \
    git \
    unzip \
    python3 \
    sed \
    make \
    gcc \
    g++ \
    patch \
    gzip \
    bzip2 \
    tar \
    xz-utils \
    libncurses-dev \
    libssl-dev \
    ca-certificates \
    locales \
    perl \
    libperl-dev \
    perl-modules \
    picocom \
    && rm -rf /var/lib/apt/lists/*

# -----------------------------------------------------------------------------
# Locale setup (Buildroot scripts expect sane UTF-8 locale)
# -----------------------------------------------------------------------------
RUN locale-gen en_US.UTF-8

# -----------------------------------------------------------------------------
# Create non-root user (avoid root build issues)
# -----------------------------------------------------------------------------
RUN useradd -ms /bin/bash builder

USER builder
WORKDIR /home/builder

# -----------------------------------------------------------------------------
# Clone Buildroot
# -----------------------------------------------------------------------------
RUN git clone https://github.com/buildroot/buildroot.git

WORKDIR /home/builder/buildroot

# -----------------------------------------------------------------------------
# STM32MP157A DK1 configuration
# -----------------------------------------------------------------------------
RUN make stm32mp157a_dk1_defconfig

# -----------------------------------------------------------------------------
# Build (FIX: single-thread first for stability in Docker)
# -----------------------------------------------------------------------------
RUN make -j1

# -----------------------------------------------------------------------------
# Default shell
# -----------------------------------------------------------------------------
CMD ["/bin/bash"]
