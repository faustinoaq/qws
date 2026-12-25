#!/usr/bin/env bash
# serve-llama.sh [extra flags]: patched llama.cpp, whole model on the GPU, port 8139
H=$(cd "$(dirname "$0")" && pwd); C=${C:-65536}; KS=${KS:-f16}; KG=${KG:-q8_0}
exec $H/src/llama/build/bin/llama-server -m $H/models/Muse-Glimmer-1.5-30B-GSQ-RCO-IQ3_XXS.gguf -ngl 99 -ot token_embd.weight=CPU \
 -c $C -b ${B:-1024} -ub ${UB:-256} -fa on -ctk $KG -ctv $KG --cache-type-k-swa $KS --cache-type-v-swa $KS -np 1 -t 6 --jinja \
 --temp 1.0 --top-p 0.95 --top-k 64 --alias glimmer --host 127.0.0.1 --port 8139 "$@"
