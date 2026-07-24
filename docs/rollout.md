# Rollout

Rollout runs a trained policy autonomously on the physical follower arm —
no teleoperation, no leader arm needed.

## Basic command

```bash
lerobot-rollout \
  --strategy.type=base \
  --policy.path=<username>/<policy-name> \
  --robot.type=so101_follower \
  --robot.port=/dev/tty.usbmodem5B140334811 \
  --robot.id=waldo_follower_arm \
  --robot.cameras="{ front: {type: opencv, index_or_path: 0, width: 1280, height: 720, fps: 30}}" \
  --task="<task description matching training>" \
  --duration=60 \
  --policy.device=mps \
  --policy.temporal_ensemble_coeff=0.01
```

**`--task` must match (or closely match) the task string used during
training** — ACT conditions on this description, so it determines which
learned behavior is invoked. This also means a single trained policy that
saw multiple distinct task strings during training can be steered by
changing `--task` at rollout time.

## `--policy.device`

- `cuda` — NVIDIA GPU (not applicable on Mac)
- `mps` — Apple Silicon GPU (used here for local rollout)
- `cpu` — fallback, noticeably slower; inference lag under CPU can itself
  cause jittery motion (see below)

## Smoothing jittery motion

ACT predicts action *chunks* (a block of future actions) rather than one
action at a time, executing the chunk before predicting the next. If
inference is slow relative to execution, this shows up as visible
stepwise/jittery motion at chunk boundaries.

**`--inference.type=rtc`** is *not* compatible with ACT — it's designed for
slower VLA models (Pi0, Pi0.5, SmolVLA) whose `predict_action_chunk()`
accepts an `inference_delay` parameter that ACT's does not:

```
TypeError: ACTPolicy.predict_action_chunk() got an unexpected keyword argument 'inference_delay'
```

**For ACT specifically, use temporal ensembling instead:**

```bash
--policy.temporal_ensemble_coeff=0.01
```

This blends overlapping predictions from consecutive chunks instead of
executing each chunk as a hard block, smoothing the seams. Lower values
blend more aggressively (smoother, more damped); higher values trust the
newest prediction more.

## Known failure modes observed

| Symptom | Likely cause |
|---|---|
| Jittery/stepwise motion | Inference latency / no temporal ensembling |
| Arm reaches short of target ("undershoot") | Depth/distance is hard to learn from a single top-down RGB camera; insufficient distance variation in training data |
| Confused / erratic motion | Undertrained policy (too few episodes/steps) |
| Grabs wrong object | No distractor objects shown during training for a discrimination task |

See [troubleshooting.md](troubleshooting.md) for more detail and fixes in
progress.
