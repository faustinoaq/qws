# Glimmer helpers. Source this from ~/.bashrc:  . ~/path/to/qws/shell/glimmer.sh
export GLIMMER_HOME="${GLIMMER_HOME:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../glimmer" && pwd)}"

# glm - Qwen Code on Muse Glimmer 1.5 (llama.cpp, port 8139, thinking: xhigh, 128K context). Starts the server if needed.
#       Settings glimmer/qwen-home/settings.json. Stop it with: glm-stop (needed before strata-up).
#       Live text: glm-tail. Speed, context and VRAM: glm-monitor
glimmer-code() {
  local g=$GLIMMER_HOME free
  if ! curl -sf -m 2 http://127.0.0.1:8139/health >/dev/null; then
    free=$(nvidia-smi --query-gpu=memory.free --format=csv,noheader,nounits)
    if [ "${free:-0}" -lt 11500 ]; then echo "glm: needs 11500 MiB of free VRAM, there are ${free:-0}. Stop Strata and close Chrome." >&2; return 1; fi
    "$g/glimmer.sh" start || return 1
  fi
  QWEN_HOME="$g/qwen-home" OPENAI_API_KEY=local OPENAI_BASE_URL=http://127.0.0.1:8139/v1 OPENAI_MODEL=glimmer \
  QWEN_STREAM_IDLE_TIMEOUT_MS=1800000 QWEN_STREAM_MAX_LIFETIME_MS=7200000 \
  QWEN_CODE_SUPPRESS_YOLO_WARNING=1 qwen --yolo -m glimmer "$@"
}
alias glm='glimmer-code'
alias glm-stop='"$GLIMMER_HOME/glimmer.sh" stop'
