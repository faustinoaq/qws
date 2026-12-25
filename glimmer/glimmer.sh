#!/usr/bin/env bash
# glimmer.sh start|stop|status|log: Glimmer 1.5 on patched llama.cpp, port 8139, 131K context, detached from the terminal
H=$(cd "$(dirname "$0")" && pwd); U=glimmer-server
case "$1" in
start) V=(); [ -e $H/models/mmproj-Muse-Glimmer-1.5-30B-INT4.gguf.ok ] && V=(--mmproj $H/models/mmproj-Muse-Glimmer-1.5-30B-INT4.gguf --no-mmproj-offload --image-max-tokens 1024)
 systemctl --user reset-failed $U 2>/dev/null
 systemd-run --user --quiet --unit=$U -p Restart=on-failure -E LLAMA_SERVER_SLOTS_DEBUG=1 -E KG=q4_0 -E KS=q8_0 -E C=131072 -E B=256 -E UB=128 $H/serve-llama.sh \
  --model-draft $H/models/Muse-Glimmer-DFlash-mix.gguf -ngld 99 -ctkd q8_0 -ctvd q8_0 --spec-type draft-dflash --spec-draft-n-max 3 "${V[@]}" || exit 1
 for i in $(seq 90); do curl -sf -m 2 http://127.0.0.1:8139/health >/dev/null && { echo "ready ${i}s"; exit; }; sleep 1; done; echo "not ready, see: $0 log"; exit 1;;
stop) systemctl --user stop $U;;
status) systemctl --user is-active $U; nvidia-smi --query-gpu=memory.used,memory.free --format=csv,noheader;;
log) journalctl --user -u $U -n ${2:-40} --no-pager;;
*) sed -n 2p "$0";;
esac
