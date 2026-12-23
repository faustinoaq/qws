# qws

Shell tools to run [Qwen Code](https://github.com/QwenLM/qwen-code) on a local Qwen4-35B-A3B served by Strata (Windows host), used from WSL.

## Specs

| Item | Value |
|---|---|
| GPU / CPU / RAM | RTX 3060 12 GB, Ryzen 5 3600, 32 GB, PCIe 3.0 |
| Model | Qwen4-35B-A3B `GSQ-RCO-IQ3_XXS` |
| Server | Strata 0.1.81, 128K context, KV int8, MTP drafting, vision off |
| Client | Qwen Code 0.30.3, `reasoning_effort: xhigh` |

## Install

```bash
git clone https://github.com/faustinoaq/qws.git ~/qws
echo '. ~/qws/shell/strata.sh' >> ~/.bashrc
ln -s ~/qws/bin/qwsl ~/.local/bin/qwsl
cp ~/qws/config/qwen-settings.json ~/.qwen/settings.json
npm i -g @qwen-code/qwen-code
```

## Usage

| Command | What it does |
|---|---|
| `strata-up [vision]` | Start or restart Strata and wait until the API answers |
| `strata-down` | Stop Strata |
| `qws [args]` | Qwen Code (`--yolo`) on Strata |
| `qwsl phases/` | Run `phases/*.md` in name order, one new qwen session per phase, visible console, auto-advance |
| `qwsl -m phases/` | Same, but you type `/quit` to go to the next phase |
| `qwsl -a phases/` | Headless, logs in `phases/logs/`, repeats a phase once if its files are missing, stops at the first failed phase |
| `qwsl phases/ 3` | Start at phase 3 |

Workflow:

1. Run `qws` with [prompts/master-prompt.md](prompts/master-prompt.md). It writes `SPEC.md` (your goal word for word), `PLAN.md` and `phases/NN-*.md`; the last phase reviews the work against `SPEC.md`.
2. Review the plan.
3. Run `qwsl phases/`.

For visual work (3D scene, web page), put reference photos in `refs/` and start Strata with `strata-up vision`. The plan then compares previews with the photos in each visual phase and adds two rounds of review (an outside critic session) and fix. It looks better but takes longer: in one run each, a Blender orrery took 12 h 26 min instead of 4 h 21 min. The critics did not catch hidden mechanical errors, so ask for concrete checks for those.

After each phase `qwsl` checks the disk instead of trusting the model: the files in the phase's `FILES: a.js, b.html` line must exist and not be empty, and `PLAN.md` must have been updated.

Strata cuts a reply's thinking at 32K tokens. So that Qwen doesn't think the same thing again, `qwsl` tells every phase to:

- save its results so far and the next step in `phases/logs/progress-NN.md`, and continue from that file after a cut or in a new session
- calculate with a small script instead of by hand, unless the phase forbids running code

With `-a`, a phase whose thinking is cut 3 times in a row without any file changing is closed and continued in a new session, up to 2 times. There is no time limit.

## Results

### Speed

| | GSQ-RCO-IQ3_XXS | Balanced (4.85 bpw) |
|---|---|---|
| Output, 9K prompt | 108-122 tok/s | 28-29 tok/s |
| Output, 28.5K prompt | 78 tok/s | 28.6 tok/s |
| Prompt reading | 1384-2382 tok/s | 1293-1561 tok/s |
| Start to ready | 40 s | 80 s |

### Pulse: full-stack dashboard

| | GSQ | Compact | Balanced |
|---|---|---|---|
| Hidden checks passed | 10/10 | 10/10 | 10/10 |
| Time | 346 s | 625 s | 1345 s |

### qwsl: expense app (Node + SQLite, 6 phases)

| Phase | Done at | Time |
|---|---|---|
| Plan files written by `qws` | 03:11:27 | - |
| 01 server + DB | 03:16:18 | ≤ 4m51s (includes review) |
| 02 auth | 03:19:01 | 2m43s |
| 03 expenses API | 03:21:27 | 2m26s |
| 04 frontend | 03:24:53 | 3m26s |
| 05 category chart | 03:26:53 | 2m00s |
| 06 tests + README | 03:29:26 | 2m33s |

Total: 18 min. Tests pass 2/2.
