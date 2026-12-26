#!/usr/bin/env bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

codename=$(. /etc/os-release; echo "$VERSION_CODENAME")
sources_file=/etc/apt/sources.list.d/jdxcode-ubuntu-mise.sources

if [[ ! -f "$sources_file" ]]; then
    add-apt-repository -y --no-update ppa:jdxcode/mise

    mv "${sources_file%.sources}-$codename.sources" "$sources_file"
fi

sed -i 's/^Suites:.*/Suites: resolute/' "$sources_file"

apt update

apt install -y \
    bind9-dnsutils \
    bubblewrap \
    build-essential \
    ca-certificates \
    curl \
    fd-find \
    fuse-overlayfs \
    git \
    htop \
    iproute2 \
    jq \
    lsof \
    micro \
    mise \
    openssh-client \
    passt \
    pkg-config \
    podman \
    podman-compose \
    ripgrep \
    tree \
    rsync \
    uidmap \
    unzip \
    wget \
    zip

# allows your user-level systemd services to run without an active login session
loginctl enable-linger dev

# Workaround for Ubuntu bug #2154379
profile=/etc/apparmor.d/usr.bin.pasta
local_profile=/etc/apparmor.d/local/usr.bin.pasta
include='include if exists <local/usr.bin.pasta>'
rule='signal (receive) set=(term) peer=podman,'

if [[ -f "$profile" ]]; then
  install -d -m 755 /etc/apparmor.d/local
  touch "$local_profile"

  if ! grep -Fq "$include" "$profile"; then
    sed -i "/^}$/i\\  $include" "$profile"
  fi

  if ! grep -Fxq "$rule" "$local_profile"; then
    printf '%s\n' \
      '# Workaround for Ubuntu bug #2154379' \
      "$rule" >> "$local_profile"
  fi

  apparmor_parser -r "$profile"
fi
