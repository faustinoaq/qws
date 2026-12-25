# Strata + qws helpers. Source this from ~/.bashrc:  . ~/path/to/qws/shell/strata.sh
# Strata runs on the Windows host; WSL uses networkingMode=mirrored, so 127.0.0.1 reaches it.
export STRATA_URL="${STRATA_URL:-http://127.0.0.1:8080}"
# SSH sessions don't get the Windows PATH that WSL adds, so powershell.exe would be missing there.
case ":$PATH:" in *WindowsPowerShell/v1.0*) ;; *) PATH="$PATH:/mnt/c/WINDOWS/System32:/mnt/c/WINDOWS/System32/WindowsPowerShell/v1.0/" ;; esac

# strata-up [vision] - start (or restart) Qwen4 GSQ-RCO-IQ3_XXS in its own PowerShell window, wait until it answers.
#   Vision is off by default to save VRAM (the preset does not remember --vision, so always start through this).
strata-up() {
  local vis=off preset="GSQ 128K" slug=gsq-128k
  [ "$1" = vision ] && vis=on
  # Strata's engine log lives in the Windows user's %LOCALAPPDATA% (works for any Windows user name)
  local lad; lad=$(cd /mnt/c && cmd.exe /c 'echo %LOCALAPPDATA%' 2>/dev/null | tr -d '\r')
  local log; log="$(wslpath "$lad")/Strata/launch/$slug.engine.log"
  local before; before=$(grep -ac 'engine started' "$log" 2>/dev/null)
  (cd /mnt/c && powershell.exe -NoProfile -Command "Start-Process powershell -ArgumentList '-NoExit','-Command','strata launch --preset ''$preset'' --vision $vis --mtp on --restart --yes'")
  echo -n "Starting Strata ($preset, vision $vis) in a new PowerShell window"
  for i in $(seq 1 120); do
    if [ "$(grep -ac 'engine started' "$log" 2>/dev/null)" != "$before" ] && curl -s -m 2 -o /dev/null "$STRATA_URL/v1/models"; then
      echo " - ready at $STRATA_URL"; return 0
    fi
    echo -n .; sleep 2
  done
  echo " - not answering after 4 min, look at the Strata window"; return 1
}

# strata-down - stop the Strata engine
strata-down() { (cd /mnt/c && powershell.exe -NoProfile -Command "strata launch --stop --preset 'GSQ 128K'"); }

# qws - Qwen Code on Strata (settings in ~/.qwen/settings.json: xhigh thinking, 128K context, telemetry off)
qwen-strata() {
  OPENAI_API_KEY=strata-local OPENAI_BASE_URL="$STRATA_URL/v1" OPENAI_MODEL=qwen4-35b-a3b-gsq-rco-iq3_xxs \
  QWEN_CODE_SUPPRESS_YOLO_WARNING=1 qwen --yolo "$@"
}
alias qws='qwen-strata'
# qws-blender - the same with Blender connected (MCP server mcp-for-blender, needs uvx). Apart from qws because it adds ~20 s to each start.
qws-blender() { qwen-strata --mcp-config '{"mcpServers":{"blender":{"command":"uvx","args":["mcp-for-blender"]}}}' "$@"; }
