# qws

Shell tools to run [Qwen Code](https://github.com/QwenLM/qwen-code) on a local Qwen4-35B-A3B served by Strata (Windows host), used from WSL.

It also has an optional three-step flow, [glmq](#optional-glmq-muse-glimmer-15--qwen4): a second local model, Muse Glimmer 1.5, plans and reviews the work.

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
| `qws-blender [args]` | Same, with Blender connected ([mcp-for-blender](https://pypi.org/project/mcp-for-blender/), needs `uvx`); starting takes about 20 s longer |
| `qwsl phases/` | Run `phases/*.md` in name order, one new qwen session per phase, visible console, auto-advance |
| `qwsl -m phases/` | Same, but you type `/quit` to go to the next phase |
| `qwsl -a phases/` | Headless, logs in `phases/logs/`, repeats a phase once if its files are missing, stops at the first failed phase |
| `qwsl phases/ 3` | Start at phase 3 |
| `qwsl -b phases/` | With Blender connected; goes with any mode, for example `qwsl -b -a phases/` |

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

Two problems of Qwen Code 0.30.3 that the scripts work around:

- Sometimes the model stops in the middle of its thinking, and Qwen Code takes the empty reply as a finished job. `qwsl` (except with `-m`) and `glmq` notice it and continue the same session, up to 2 times.
- Qwen Code puts a space before every `@` in a prompt, which breaks addresses like `chart.js@4.4.1`. `qwsl` saves a phase that has an `@` in `phases/logs/prompt-NN.md` and tells Qwen to read that file. It doesn't fix prompts you give to `qws` or `glm` directly.

The settings here turn off Qwen Code's automatic memory: it made one more model request after each session. Notes it saved earlier are no longer read.

## Optional: glmq (Muse Glimmer 1.5 + Qwen4)

Not needed if you only use Qwen4. Glimmer 1.5 (30B) is slower but better at planning and reviewing, so `glmq` lets it plan and review while Qwen4 builds. The two don't fit together in 12 GB of VRAM: `glmq` stops one and starts the other.

1. **Plan** (Glimmer): reads `SPEC.md`, writes `PLAN.md` and `phases/`.
2. **Build** (Qwen4): one phase at a time with `qwsl -a`; the last phase is Qwen4's own review. If Qwen4 fails a phase, Glimmer finishes it.
3. **Review** (Glimmer): tests every requirement, fixes what it finds, writes `REVIEW.md`. Large fixes go to `fixes/`, Qwen4 does them and Glimmer reviews again.

| Command | What it does |
|---|---|
| `glmq` | Start, or continue after a power cut, Ctrl+C or an error. Run it in the project folder, with your request in `SPEC.md` |
| `glmq status` | Which steps are done |
| `glmq fix` | Glimmer solves the problems you wrote in `bugs.md`, then a second Glimmer session looks for what the fix broke |
| `glm [args]` | Qwen Code (`--yolo`) on Glimmer alone, starts it if needed |
| `glm-stop` | Stop Glimmer; needed before `strata-up` |
| `glm-tail`, `glm-monitor` | Live text; speed, context and VRAM |

In `bugs.md` write one point per problem: what you do, what happens, what you expected. Prompts: [prompts/glm-plan.md](prompts/glm-plan.md), [glm-review.md](prompts/glm-review.md), [glm-fix.md](prompts/glm-fix.md), [glm-fix-check.md](prompts/glm-fix-check.md).

### Install

Glimmer runs inside WSL2 on a patched llama.cpp, port 8139. It needs 11.5 GB of free VRAM (close Chrome), about 16 GB of disk for the models, systemd in WSL, `gcc-12`, `cmake`, Python 3 and the CUDA toolkit 12.0. The build is for RTX 30 cards; for others change `CMAKE_CUDA_ARCHITECTURES` in `glimmer/build.sh`.

```bash
echo '. ~/qws/shell/glimmer.sh' >> ~/.bashrc
ln -s ~/qws/bin/{glmq,glm-tail,glm-monitor} ~/.local/bin/
~/qws/glimmer/build.sh
~/qws/glimmer/download.sh start   # runs in the background and continues after a stop; progress: download.sh status
```

Speed on the RTX 3060: about 34 tok/s writing, 550 tok/s reading, 128K context.

Sources: [llama.cpp](https://github.com/ggml-org/llama.cpp) with [PR 35154](https://github.com/ggml-org/llama.cpp/pull/35154), the [RTX 3060 kernel patch by 0xVirlx](https://github.com/0xVirlx/muse-glimmer-1.5-rtx3060-12gb), the [GSQ-RCO model by ISTA-DASLab](https://huggingface.co/ISTA-DASLab/Muse-Glimmer-1.5-30B-GSQ-RCO-GGUF) and the [DFlash drafter by Betelgeuse](https://huggingface.co/Betelgeuse-AI/Muse-Glimmer-1.5-30B-Betelgeuse-GGUF). They are downloaded, not copied here.

### One large test

A browser spreadsheet (formulas, undo, charts, CSV) in 9 phases, one run:

| Step | Time |
|---|---|
| Plan (Glimmer) | 22 min |
| Build (Qwen4), including its own review phase of 98 min | 348 min |
| Review (Glimmer) | 62 min |

It ended with 301 of 307 hidden engine checks and 29 of 30 page checks passing, but pasting from another program did not work and three smaller problems remained, while the models' own tests all passed. `glmq fix`, tried on a copy with those 4 problems in `bugs.md`, solved them in 34 min, but it broke or left broken related features: only 7 of 20 hidden checks on them passed. The second session (51 min) found and fixed most of them: 24 of 25 (some checks could not run before). One bug, pasting with Windows line breaks, was fixed by hand. So try the result yourself before trusting it, also after `glmq fix`.

For small tasks, `glm` alone was faster and as good.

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
