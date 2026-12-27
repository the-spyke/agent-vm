# agent-vm

A reproducible, VM-based development environment for Linux and macOS
using Lima.

Designed to isolate AI coding agents from the host operating system
while providing a consistent toolchain across machines.

## Architecture

- Lima with QEMU/KVM on Linux and Virtualization.framework on macOS
- Ubuntu guest
- Rootless Podman and Podman Compose
- VS Code Remote SSH
- 1Password SSH agent forwarding for Git authentication and signing
- No host filesystem mounts
- [mise](https://mise.jdx.dev/) as the system/project toolchain manager.

## Repository structure

| File                  | Description                             |
| --------------------- | --------------------------------------- |
| `dev.yml`             | Lima `dev` VM configuration             |
| `provision-system.sh` | System packages and configuration       |
| `provision-user.sh`   | User environment and development tools  |
| `config/`             | Additional config files for the vm user |

## Prerequisites

### Ubuntu

Install Lima through Nix:

```sh
nix profile install nixpkgs#lima
```

Ensure that your user has access to `/dev/kvm`.

### macOS

Install Lima through Homebrew:

```sh
brew install lima
```

## Setup

### Create the VM

```sh
limactl start --name=dev ./dev.yml
```

System and user provisioning scripts are included in the VM
configuration and executed by Lima.

### Configure SSH

Add the following to the host's `~/.ssh/config`:

```ssh-config
Host lima-dev
    ControlMaster no
    ControlPath none
    ControlPersist no
    Include ~/.lima/dev/ssh.config
```

Connect to the VM:

```sh
ssh lima-dev
```

### Configure 1Password (optional)

Enable the SSH agent in the 1Password desktop application.

On macOS, create a symlink to match the Linux socket path:

```sh
mkdir -p ~/.1password

ln -s \
  "$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock" \
  "$HOME/.1password/agent.sock"
```

Add agent forwarding to the `lima-dev` SSH configuration,
before the `Include` directive:

```ssh-config
ForwardAgent ~/.1password/agent.sock
```

Verify forwarding from inside the VM:

```sh
ssh-add -l
```

Private keys remain in 1Password on the host.

### Configure VS Code

Install the Remote - SSH extension on the host:

```sh
code --install-extension ms-vscode-remote.remote-ssh
```

Connect using **Remote-SSH: Connect to Host...** and select `lima-dev`.

Install development extensions, including AI coding agents,
on the remote extension host rather than locally.

Clone repositories directly into the VM.

## Lifecycle management

| Operation          | Command               |
| ------------------ | --------------------- |
| Start              | `limactl start dev`   |
| Stop               | `limactl stop dev`    |
| Restart            | `limactl restart dev` |
| Status             | `limactl list`        |
| Connect            | `ssh lima-dev`        |
| Edit configuration | `limactl edit dev`    |

Prefer standard SSH over `limactl shell` to use the configured
SSH agent forwarding.

## Reprovisioning

Lima embeds external provisioning scripts into the instance
configuration at creation time.

To apply updated scripts to an existing VM without recreating it:

```sh
ssh -a -T lima-dev 'sudo -n bash -s' < provision-system.sh
ssh -a -T lima-dev 'bash -s' < provision-user.sh
```

Provisioning scripts should be idempotent and safe to execute
multiple times.

## Container development

Run containers as the regular guest user:

```sh
podman compose up -d
podman compose down
```

Development server ports can be forwarded to the host through
the VS Code Ports panel or standard SSH port forwarding.

## Security model

The VM is the primary isolation boundary.

- Host filesystem mounts are disabled.
- Development tools and AI agents execute inside the guest.
- Different trust contexts should use separate VM instances.
- Containers run in rootless mode.
- SSH private keys remain on the host.
- Agent forwarding grants access to signing operations, not
  private key material.
- Per-request SSH key authorization in 1Password is recommended.
- Credentials and secrets must not be committed to this repository.

The VM is not a network-isolated environment. Additional network
restrictions may be required for untrusted workloads.

## Q&A

1. Why mix `apt` and `mise` instead of using `NixOS` for the VM? You even install `lima` from `nix` on you Linux host.
   > Because not every dev team agrees or even strong enough for `nix`.

## Troubleshooting

### QEMU executable not found on Linux

If Nix-packaged Lima fails to locate QEMU install from apt:

```sh
$ sudo apt install qemu-system-x86
```

### SSH agent not available

Ensure that agent forwarding is enabled and SSH connection
multiplexing is disabled for `lima-dev`.

### Podman fails to clean up networking

Ubuntu bug #2154379 affects the AppArmor profile for `pasta`,
preventing Podman from terminating its networking process.

The required AppArmor permission is:

```apparmor
signal (receive) set=(term) peer=podman,
```

## References

- [Lima](https://lima-vm.io/)
- [Podman](https://podman.io/)
- [VS Code Remote SSH](https://code.visualstudio.com/docs/remote/ssh)
- [1Password SSH agent forwarding](https://www.1password.dev/ssh/agent/forwarding)
- [Ubuntu bug #2154379](https://bugs.launchpad.net/bugs/2154379)

## License

[MIT](/LICENSE)
