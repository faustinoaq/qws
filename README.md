# qws

Shell tools to run [Qwen Code](https://github.com/QwenLM/qwen-code) on a local Qwen4-35B-A3B served by Strata (Windows host), used from WSL.

| Tool | What it does |
|---|---|
| `strata-up [vision]` | Starts or restarts Strata with the `GSQ 128K` preset in its own PowerShell window and waits until the API answers |
| `strata-down` | Stops the Strata engine |
| `qws [args]` | `qwen --yolo` pointed at Strata (`$STRATA_URL/v1`, OpenAI-compatible) |
| `qwsl <dir> [N]` | Runs `<dir>/*.md` as phase prompts in name order, one new qwen session per phase, starting at phase N |

## Setup

| Item | Value |
|---|---|
| GPU / CPU / RAM | RTX 3060 12 GB, Ryzen 5 3600, 32 GB, PCIe 3.0 |
| Model | Qwen4-35B-A3B `GSQ-RCO-IQ3_XXS` (API id `qwen4-35b-a3b-gsq-rco-iq3_xxs`) |
| Server | Strata 0.1.81, 128K context, KV int8, MTP drafting, vision off, 1 slot |
| Client | Qwen Code 0.30.3, `reasoning_effort: xhigh`, `max_tokens` 65536 |
| Network | WSL `networkingMode=mirrored`, so `127.0.0.1:8080` reaches the Windows host |

## Install

```bash
git clone https://github.com/faustinoaq/qws.git ~/qws
echo '. ~/qws/shell/strata.sh' >> ~/.bashrc
ln -s ~/qws/bin/qwsl ~/.local/bin/qwsl
cp ~/qws/config/qwen-settings.json ~/.qwen/settings.json   # or merge it by hand
npm i -g @qwen-code/qwen-code
```

`strata-up` reads the engine log at `/mnt/c/Users/user/AppData/Local/Strata/...`. Change `user` to your Windows user name.

## qwsl

```bash
qwsl fases/       # visible qwen console per phase, moves to the next phase on its own
qwsl -m fases/    # visible console, you type /quit to move to the next phase
qwsl -a fases/    # headless, logs in fases/logs/, stops at the first failed phase
qwsl fases/ 3     # start at phase 3
```

- The default mode appends one line to each prompt: when the phase is done and verified, `touch <dir>/.done-NN`. A watcher sees the file and closes qwen 6 s later, and the next phase opens.
- If qwen exits without the file, qwsl asks: `r` repeats the phase, Enter goes to the next one, `q` stops.
- Phase number = position in name order (`01-x.md`, `02-y.md`, ...), not the number in the file name.
- PLAN.md (status checkboxes + notes) is the only memory shared between phases.

Workflow:

1. `qws` with [prompts/master-prompt.md](prompts/master-prompt.md). It writes `PLAN.md` and `fases/NN-*.md`, no code.
2. Review and edit the plan.
3. `qwsl fases/`

## Results

### Speed (2026-12-16, same PC, Strata 0.1.81)

| | GSQ-RCO-IQ3_XXS | Balanced (4.85 bpw) |
|---|---|---|
| Output, 9K prompt | 108-122 tok/s | 28-29 tok/s |
| Output, 28.5K prompt | 78 tok/s | 28.6 tok/s |
| Prompt reading | 1384-2382 tok/s | 1293-1561 tok/s |
| Start to ready | 40 s | 80 s |

### Agentic tasks with `qws` at xhigh

| Task | GSQ | Balanced | Compact |
|---|---|---|---|
| 09-pulse: full-stack dashboard, hidden `verify.sh` with 10 checks | 10/10 in 346 s | 10/10 in 1345 s | 10/10 in 625 s |
| Ledger: web app with login | 567 s, served (HTTP 200), had a login bug | - | - |
| Orbit: three.js scene | 62 s, served (HTTP 200) | - | - |
| Horse: browser game | 176 s, served (HTTP 200) | stopped after 12 min, no files | - |

Ledger, Orbit and Horse were checked by opening them, not by a grader.

### qwsl on a real project (2026-12-16)

Expense app: Node + SQLite, login, expenses by category, month filter, category chart. The plan had 6 phases and ran in default mode.

| Phase | Done at | Time |
|---|---|---|
| Plan files written by `qws` | 03:11:27 | - |
| 01 server + DB | 03:16:18 | ≤ 4m51s (includes review) |
| 02 auth | 03:19:01 | 2m43s |
| 03 expenses API | 03:21:27 | 2m26s |
| 04 frontend | 03:24:53 | 3m26s |
| 05 category chart | 03:26:53 | 2m00s |
| 06 tests + README | 03:29:26 | 2m33s |

- Total: 18 min from plan to finished app.
- Size: about 1.2K lines of JS, HTML and tests.
- Tests: `node --test` passes 2/2.
- `PLAN.md`: all 6 phases checked, with notes from each phase.

### Quality reference

Artificial Analysis Intelligence Index for full Qwen4-35B-A3B at xhigh is about 25, roughly DeepSeek R1 / Claude 3.7 Sonnet. The IQ3_XXS quant was not scored separately. It does well on small, well-specified phases and misses details on large single prompts, which is why qwsl splits work into phases.

## Files

```
bin/qwsl                   phase loop
shell/strata.sh            strata-up, strata-down, qws (source from ~/.bashrc)
config/qwen-settings.json  ~/.qwen/settings.json used for the results above
prompts/master-prompt.md   planning prompt (Spanish) that writes PLAN.md + fases/
```
