#!/bin/sh
# Clone or update llama.cpp and build llama-server with CUDA. Rocky 8's gcc 8 is too old: uses gcc-toolset-13.
# CUDA_ARCH: 89 = RTX 40xx, 86 = RTX 30xx, 120 = RTX 50xx.
set -e
[ -f /opt/rh/gcc-toolset-13/enable ] && . /opt/rh/gcc-toolset-13/enable
export PATH=/usr/local/cuda/bin:$PATH
[ -d ~/llama.cpp ] || git clone https://github.com/ggml-org/llama.cpp ~/llama.cpp
cd ~/llama.cpp && git pull --ff-only
cmake -B build -DGGML_CUDA=ON -DCMAKE_CUDA_ARCHITECTURES="${CUDA_ARCH:-89}" -DCMAKE_CUDA_HOST_COMPILER="$(command -v g++)" \
  -DLLAMA_CURL=OFF -DCMAKE_BUILD_TYPE=Release
cmake --build build -j "$(nproc)" --target llama-server
echo "built; run ./restart.sh"
