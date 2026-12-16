#!/bin/sh
# Prepare a Rocky Linux 8 (RHEL 8 family) x86_64 server for CodeFO. Run once as a user with sudo; read it first.
# Safe to re-run. Installs: git, make, cmake, curl, Python 3.9 (+ pip), gcc-toolset-13 with ASan/UBSan, Node.js 20
# (for the Kilo CLI), and the Kilo CLI itself. Optional flags:
#   --docker   Docker CE (replacing podman) and arm64 emulation (binfmt/qemu) for cross-arch builds
#   --cuda     reminds what the NVIDIA driver + CUDA toolkit need (installed by hand: they depend on the GPU)
set -eu
docker=0; cuda=0
for a in "$@"; do case "$a" in --docker) docker=1 ;; --cuda) cuda=1 ;; esac; done

sudo dnf -y install dnf-plugins-core git make cmake tar xz curl python39 python39-pip \
  gcc-toolset-13 gcc-toolset-13-libasan-devel gcc-toolset-13-libubsan-devel procps-ng
sudo alternatives --set python3 /usr/bin/python3.9 || true

if ! command -v node >/dev/null 2>&1; then
  sudo dnf -y module reset nodejs && sudo dnf -y module enable nodejs:20 && sudo dnf -y install nodejs
fi
if [ ! -x "$HOME/.kilo/bin/kilo" ] && ! command -v kilo >/dev/null 2>&1; then
  echo "Install the Kilo CLI by its official instructions. CodeFO looks for ~/.kilo/bin/kilo; another agent CLI can be"
  echo "used by setting AGENT_CMD in ~/.config/codefo/config on your machine (docs/SERVER.md)."
fi

if [ "$docker" = 1 ]; then
  if ! command -v docker >/dev/null 2>&1 || docker --version 2>/dev/null | grep -qi podman; then
    sudo dnf -y remove podman buildah runc podman-docker || true
    sudo dnf config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
    sudo dnf -y install docker-ce docker-ce-cli containerd.io
  fi
  sudo systemctl enable --now docker
  sudo usermod -aG docker "$USER"
  sudo docker run --privileged --rm tonistiigi/binfmt --install arm64
fi

[ "$cuda" = 1 ] && cat <<'EON'
CUDA: install the NVIDIA driver and the CUDA toolkit for your GPU (https://developer.nvidia.com/cuda-downloads,
RHEL 8 x86_64), reboot, check `nvidia-smi`, then run ~/codefo/llm/build-llama.sh (CUDA_ARCH=89 for RTX 40xx).
EON

cat <<'EON'

Next (docs/SERVER.md):
  1. Download a GGUF model into ~/models and set MODEL in ~/codefo/llm/llm.conf
  2. ~/codefo/llm/build-llama.sh, then ~/codefo/llm/start.sh
  3. Copy kilo.jsonc.example to ~/.config/kilo/kilo.jsonc (limits = CTX)
  4. From your machine: cfo doctor
EON
