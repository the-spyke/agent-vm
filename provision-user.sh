#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

mkdir -p \
  "$HOME/Projects" \
  "$HOME/.local/bin" \
  "$HOME/.config" \
  "$HOME/.codex"

install -d -m 700 "$HOME/.ssh"

touch "$HOME/.ssh/github-signing.pub"

git config --global commit.gpgsign true
git config --global core.editor "code --wait"
git config --global gpg.format ssh
git config --global gpg.ssh.program ssh-keygen
git config --global init.defaultBranch main
git config --global user.signingkey "$HOME/.ssh/github-signing.pub"

systemctl --user enable --now podman.socket

podman_socket='export DOCKER_HOST="unix://${XDG_RUNTIME_DIR}/podman/podman.sock"'
printf '%s\n' "$podman_socket" >> ~/.bashrc

activation='eval "$(mise activate bash)"'
grep -qxF "$activation" ~/.bashrc 2>/dev/null || printf '%s\n' "$activation" >> ~/.bashrc

mise activate bash
mise install

mise exec -- playwright-cli install-browser chrome --with-deps
mise exec -- playwright-cli install --skills=agents --global
