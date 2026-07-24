# Training

Training is done on Google Colab (free-tier T4 GPU). Local training was not
used for full runs, since Colab's GPU is significantly faster than the Mac's
CPU/MPS for this workload.

## Policy choice: ACT

[ACT (Action Chunking Transformer)](https://huggingface.co/docs/lerobot/act)
was used for all tasks in this repo. It's well suited to small, focused,
single/few-task datasets like these — SmolVLA (a vision-language-action
model better suited to large multi-task datasets with natural-language
conditioning) was considered but decided against, since ~30-50 episode
datasets don't have enough diversity for a VLA's strengths to pay off, and
it trains far slower (~5 hrs for 20k steps vs ~1.5 hrs for 100k steps on an
A100, per HF's reference numbers).

## Basic command

```bash
lerobot-train \
  --dataset.repo_id=<username>/<dataset-name> \
  --policy.type=act \
  --output_dir=outputs/train/<run-name> \
  --job_name=<run-name> \
  --policy.device=cuda \
  --wandb.enable=true \
  --policy.repo_id=<username>/<policy-name> \
  --batch_size=8 \
  --steps=<N>
```

## Choosing step count

Step count should scale with dataset size, not be a fixed default:

- 5 episodes (smoke test): 2,000 steps was enough to validate the pipeline
- 30 episodes: 10,000 steps — loss curve had converged (flat) well before
  the end, suggesting the dataset was the limiting factor, not step count
- 50 episodes: 15,000 steps

**Reading the loss curve matters more than hitting a specific step count.**
If `train/loss` has flattened out well before the run ends, more steps on
the same data won't help much — that's a sign to get more/better data
(more episodes, more variation) rather than just training longer.

## Colab-specific gotchas

### Free tier compute budget

Free-tier Colab sessions are capped (observed: "this runtime may last up to
3 hours"). Estimate total training time before kicking off a long run:

```
total_seconds = steps / steps_per_second
```

`steps_per_second` is shown live in the tqdm progress bar once training
starts (typically ~1.0–1.25 steps/s for ACT on a T4 at batch size 8). If the
estimate exceeds your remaining runtime budget, reduce `--steps` rather than
risk an unrecoverable mid-run disconnect.

### Keeping the session alive

- Keep the laptop plugged in, lid open, display awake
  (`caffeinate -d` in a separate Terminal tab on Mac prevents sleep)
- Keep the Colab browser tab open and visible
- Stay on stable internet — a dropped connection disconnects the runtime
  regardless of local sleep settings

### `FileExistsError: Output directory ... already exists`

`lerobot-train` refuses to overwrite an existing `--output_dir` unless
`--resume=true` is passed. Either:

```python
!rm -rf outputs/train/<run-name>
```

or use a new `--output_dir` / `--job_name` per run to avoid collisions with
previous attempts.

### Resuming / continuing training

To continue training a previously trained policy instead of starting fresh:

```bash
--policy.pretrained_path=<username>/<previous-policy-name>
```

## Environment version mismatches (local vs. Colab)

`lerobot` does not pin its version dynamically from git — `pyproject.toml`
has a static version string, so `pip show lerobot` is **not reliable** for
confirming you're on the same code as Colab. If a policy trained on Colab
fails to load locally with an error like:

```
draccus.utils.DecodingError: The fields `pretrained_revision` are not valid for ACTConfig
```

...it means the local install's code is older than what produced the
policy config. Fix: do a fresh `git clone` of `lerobot` locally (rather than
trying to patch a shallow/partial clone), reinstall with `pip install -e .`,
and confirm the relevant field exists in the source:

```bash
grep -rn "pretrained_revision" src/lerobot/configs/policies.py
```

If nothing prints, the local checkout is genuinely behind — pull from
upstream `main` again.

## Monitoring via Weights & Biases

Key panels to watch:

- **`train/loss`** — should show a steep initial drop then flatten; a
  clean converging curve indicates a healthy run
- **`train/lr`** — flat line is expected (ACT default uses a constant LR,
  no schedule)
- **`train/samples_per_s`** / **`train/update_s`** — throughput sanity
  checks; large unexplained drops can indicate I/O or resource contention
