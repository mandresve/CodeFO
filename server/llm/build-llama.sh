#!/bin/sh
# Clone or update llama.cpp and build llama-server with CUDA. Rocky 8's gcc 8 is too old: uses gcc-toolset-13.
# CUDA_ARCH: 89 = RTX 40xx, 86 = RTX 30xx, 120 = RTX 50xx; without it, the one of the GPU that is here.
# LLAMA_COMMIT builds exactly that one, in LLAMA_DIR (cfo model setup does); without it, the newest in ~/llama.cpp.
set -e
[ -f /opt/rh/gcc-toolset-13/enable ] && . /opt/rh/gcc-toolset-13/enable
export PATH=/usr/local/cuda/bin:$PATH
dir=${LLAMA_DIR:-$HOME/llama.cpp}; url=${LLAMA_URL:-https://github.com/ggml-org/llama.cpp}
arch=${CUDA_ARCH:-$(nvidia-smi --query-gpu=compute_cap --format=csv,noheader 2>/dev/null | head -1 | tr -cd 0-9)}
if [ -n "${LLAMA_COMMIT:-}" ]; then
  [ -d "$dir/.git" ] || git init -q "$dir"
  cd "$dir"; git fetch -q --depth 1 "$url" "$LLAMA_COMMIT"; git checkout -q "$LLAMA_COMMIT"
else
  [ -d "$dir" ] || git clone "$url" "$dir"
  cd "$dir"; git pull --ff-only
fi
cmake -B build -DGGML_CUDA=ON -DCMAKE_CUDA_ARCHITECTURES="${arch:-89}" -DCMAKE_CUDA_HOST_COMPILER="$(command -v g++)" \
  -DLLAMA_CURL=OFF -DCMAKE_BUILD_TYPE=Release
cmake --build build -j "${JOBS:-$(nproc)}" --target llama-server
echo "built; run ./restart.sh"
