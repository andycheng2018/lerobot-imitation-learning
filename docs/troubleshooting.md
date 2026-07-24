# Troubleshooting log

Issues actually hit during this project, and how they were resolved.

## Recording

**Camera glare from glossy work surface**
A shiny wood table produced a bright specular hotspot in the camera feed.
Fix: switched to a matte gray mat as the work surface.

**Missing `\` line continuation in multi-line bash command**
A dropped trailing `\` silently split one command into two, so trailing
flags (e.g. `--dataset.episode_time_s`) were never actually passed. Always
double check every line except the last ends in `\` in a multi-line command.

## Training

**`FileExistsError: Output directory ... already exists`**
`lerobot-train` won't overwrite an existing `--output_dir` without
`--resume=true`. Delete the old directory or use a new name per run.

**`SyntaxError` running a shell command in a notebook cell**
Notebook cells execute Python by default. Shell commands need a `!` prefix
(`!rm -rf ...`), or a `%%bash` cell magic at the top of the cell.

**Policy trained on Colab fails to load locally:
`draccus.utils.DecodingError: The fields 'pretrained_revision' are not
valid for ACTConfig`**
Root cause: local `lerobot` install was on older code than what produced
the policy on Colab. `pip show lerobot` version strings are **not**
reliable for comparison — `pyproject.toml` has a static version number, not
one derived from git. Fix: fresh `git clone` of `lerobot` locally (a
half-broken/shallow/partial clone is not worth patching — a clean reclone
is faster than debugging git state), reinstall with `pip install -e .`,
confirm with:
```bash
grep -rn "pretrained_revision" src/lerobot/configs/policies.py
```

**`git clone` silently fails with `exit code: 128, No available output`**
Root cause: `git-lfs` not installed — the repo has large files tracked with
LFS. Fix:
```bash
brew install git-lfs
git lfs install
```

**Colab free-tier runtime cut off mid-training risk**
"This runtime may last up to 3 hours" — a 20,000-step run estimated at
~4.5 hours would very likely get cut off before completion. Fix: reduce
`--steps` to fit the estimated runtime budget with margin, based on the
live steps/s shown in the training progress bar.

## Rollout

**`--inference.type=rtc` fails on ACT:
`ACTPolicy.predict_action_chunk() got an unexpected keyword argument
'inference_delay'`**
RTC smoothing is built for slower VLA models (Pi0/Pi0.5/SmolVLA), not ACT.
Use `--policy.temporal_ensemble_coeff` instead for ACT.

**Jittery, non-smooth arm motion during rollout**
Two contributing factors identified:
1. Inference running on CPU (no `--policy.device` set) — added
   `--policy.device=mps` for local Mac rollout
2. Action-chunk boundary jitter, inherent to ACT's chunked prediction —
   addressed with `--policy.temporal_ensemble_coeff=0.01`

**Arm reaches short of the target ("undershoot"), inconsistent left/right
accuracy**
Diagnosed as a depth-estimation limitation of a single top-down RGB camera
— distance is a harder signal to learn from 2D video than lateral position.
Loss curve on the 30-episode run had already converged/flattened by step
~5,000–6,000, indicating more training steps on the *same* data would not
help further. Response: re-recorded with 50 episodes, deliberately varying
cube distance from the arm base (not just left/right spread) across every
episode. (Longer-term fix under consideration: add a second, angled camera
for real depth/parallax cues.)
