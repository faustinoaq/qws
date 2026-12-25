#!/usr/bin/env bash
# build.sh: download llama.cpp at a fixed commit, apply three patches and build llama-server in src/llama/build (RTX 30 cards)
#   build.sh source   only download and patch. If the download is cut, run it again: it keeps the files it has
set -eu
cd "$(dirname "$0")"; mkdir -p src; cd src
C=e922afc6eaafefa3aafe1ef5a806643171b46841
K=https://raw.githubusercontent.com/0xVirlx/muse-glimmer-1.5-rtx3060-12gb/27d75189b521eee9a0128718ee1c41df29d01b62/patches/k3b-sm86-iq3xxs.patch
if [ ! -e llama/.patched ]; then
  python3 ../get-tree.py ggml-org/llama.cpp $C llama models/ docs/ media/ tests/ gguf-py/ .github/ examples/ benches/ | tee get-tree.log
  grep -q '^bad 0$' get-tree.log
  curl -fsSL --retry 5 -o pr35154.patch https://github.com/ggml-org/llama.cpp/pull/35154.diff   # smaller KV cache for the sliding-window layers
  curl -fsSL --retry 5 -o k3b.patch $K                                                          # faster IQ3 kernels for RTX 30 (sm_86)
  sha256sum -c <<'S'
e9289b4fac2dffc718e434d37eec70aba09ecfeb91b28e72cba31a8a55dd42f9  pr35154.patch
4b65ac75c0bc9ee45e6b18ff3974fbe185516238faa3e4bb86e702de5f170815  k3b.patch
S
  # those folders are not downloaded; the ceiling keeps git from taking this folder as part of the qws repo
  for p in pr35154.patch k3b.patch ../wsl-not-ready.patch; do (cd llama; GIT_CEILING_DIRECTORIES=$(dirname "$PWD") git apply --exclude='tests/*' --exclude='docs/*' --exclude='examples/*' "../$p"); done
  touch llama/.patched
fi
[ "${1:-}" != source ] || exit 0
cd llama
# the two -D flags let CUDA 12.0 compile with gcc-12
cmake -B build -DCMAKE_BUILD_TYPE=Release -DGGML_CUDA=ON -DCMAKE_CUDA_ARCHITECTURES=86 -DGGML_NATIVE=ON -DGGML_CUDA_FA_ALL_QUANTS=ON \
  -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_EXAMPLES=OFF -DLLAMA_BUILD_UI=OFF \
  -DCMAKE_C_COMPILER=gcc-12 -DCMAKE_CXX_COMPILER=g++-12 -DCMAKE_CUDA_HOST_COMPILER=g++-12 \
  -DCMAKE_CUDA_FLAGS="-D_AMXTILEINTRIN_H_INCLUDED -D_AVX512ERINTRIN_H_INCLUDED"
cmake --build build -j "$(nproc)" --target llama-server
