# lerobot-imitation-learning

Documenting my journey building and training an SO-101 robot arm to perform pick-and-place tasks using [LeRobot](https://github.com/huggingface/lerobot) and Action Chunking Transformers (ACT).

![Setup](media/imitation-learning-setup.jpeg)

## Project overview

This repo tracks the full pipeline for teaching a low-cost SO-101 robot arm to autonomously perform tasks via imitation learning:

1. **Build** — 3D-printed SO-101 leader/follower arm pair
2. **Record** — teleoperated demonstrations captured via camera + joint encoders
3. **Train** — ACT policy trained on demonstrations (Google Colab, T4 GPU)
4. **Rollout** — autonomous policy execution on the physical arm

## Hardware

- **Arm**: SO-101 follower + leader pair, 3D-printed parts (see [media/SO101-3d-printed-parts.jpeg](media/SO101-3d-printed-parts.jpeg))
- **Servos**: Feetech serial bus servos
- **Camera**: Single OpenCV-compatible webcam, top-down mount, 1280x720 @ 30fps
- **Compute**: Training on Google Colab (T4 GPU, free tier), inference/rollout on local Mac (MPS)

## Tasks trained so far

| Task | Dataset | Episodes | Policy | Status |
|---|---|---|---|---|
| Grab the blue cube | `record-test` | 5 | smoke test | ✅ pipeline validated |
| Put the blue cube in the box | `cube-in-box-30` | 30 | `cube-in-box-policy` | ⚠️ works, undershoots on distance |
| Put the blue cube in the box (v2) | `blue-cube-in-box-50` | 50 | `blue-cube-policy-v2` | 🔄 in progress — added distance variation |

See [docs/build-log.md](docs/build-log.md) for the full narrative, including issues hit and fixes.

## Quick links

- [Setup guide](docs/setup.md) — environment, dependencies, hardware bring-up
- [Recording guide](docs/recording.md) — how episodes are captured, data collection strategy
- [Training guide](docs/training.md) — Colab training workflow
- [Rollout guide](docs/rollout.md) — running trained policies on the physical arm
- [Troubleshooting](docs/troubleshooting.md) — issues hit and how they were resolved
- [Build log](docs/build-log.md) — chronological project journal with photos

## Repo structure

```
.
├── README.md
├── scripts/              # Runnable lerobot commands for record/train/rollout
├── docs/                 # Detailed guides + build log
└── media/                # Photos of the physical setup
```

## Example dataset

Sample recorded episode viewable here:
[blue-cube-in-box-50 — episode 0](https://huggingface.co/spaces/lerobot/visualize_dataset?path=%2FAndy2435%2Fblue-cube-in-box-50_20260724_142538%2Fepisode_0)

## Acknowledgments

Built on top of [Hugging Face LeRobot](https://github.com/huggingface/lerobot).
