#!/usr/bin/env bash
set -euo pipefail

mkdir -p \
  "$HOME/Projects" \
  "$HOME/.local/bin" \
  "$HOME/.config" \
  "$HOME/.codex"

install -d -m 700 "$HOME/.ssh"

touch "$HOME/.ssh/github-auth.pub"

git config --global commit.gpgsign true
git config --global gpg.format ssh
git config --global gpg.ssh.program ssh-keygen
git config --global init.defaultBranch main
git config --global user.signingkey "$HOME/.ssh/github-signing.pub"

systemctl --user enable --now podman.socket

echo 'export DOCKER_HOST="unix://${XDG_RUNTIME_DIR}/podman/podman.sock' >> ~/.bashrc
