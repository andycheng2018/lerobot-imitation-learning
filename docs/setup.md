# Setup

## Hardware

- SO-101 leader + follower arm pair (3D-printed, Feetech servos)
- 1x webcam (OpenCV-compatible), mounted top-down over the workspace
- Mac (local) for teleoperation, recording, and rollout
- Google Colab (T4 GPU, free tier) for training

![3D printed parts](../media/SO101-3d-printed-parts.jpeg)

## Software environment

Local (Mac):

```bash
# conda env used throughout this project
conda create -n lerobot python=3.12
conda activate lerobot

git clone https://github.com/huggingface/lerobot.git
cd lerobot
pip install -e .
```

> **Note:** the repo requires [git-lfs](https://git-lfs.github.com/) to clone correctly —
> without it you'll hit `fatal: the remote end hung up unexpectedly` on checkout.
> ```bash
> brew install git-lfs
> git lfs install
> ```

Colab (training):

```python
!git clone https://github.com/huggingface/lerobot.git
%cd lerobot
!pip install -e .
```

## Identify hardware ports (Mac)

```bash
ls /dev/tty.usbmodem*
```

In this setup:
- Follower arm: `/dev/tty.usbmodem5B140334811` (id: `waldo_follower_arm`)
- Leader arm: `/dev/tty.usbmodem5B141151041` (id: `waldo_leader_arm`)

## Workspace

- Matte gray surface used to avoid camera glare (glossy wood caused a bright
  reflective hotspot that risked confusing the vision model — see
  [troubleshooting.md](troubleshooting.md))
- Black tape marks workspace boundaries
- Camera framed so the full reachable workspace + target container(s) are
  always in frame, including at the corners/edges

## Weights & Biases (optional, for training logs)

```bash
wandb login
```
