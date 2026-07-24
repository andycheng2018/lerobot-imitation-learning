#!/usr/bin/env bash
# Train an ACT policy on a recorded dataset. Intended to be run on Colab
# (or any machine with a CUDA GPU) — see docs/training.md for the Colab
# workflow and gotchas (output_dir collisions, free-tier time budget, etc).
#
# Usage:
#   ./train_act.sh <dataset_repo_id> <run_name> <policy_repo_id> <steps>
#
# Example:
#   ./train_act.sh Andy2435/blue-cube-in-box-50 act_blue_cube_v2 \
#       Andy2435/blue-cube-policy-v2 15000

set -euo pipefail

DATASET_REPO_ID="${1:?Usage: $0 <dataset_repo_id> <run_name> <policy_repo_id> <steps>}"
RUN_NAME="${2:?Usage: $0 <dataset_repo_id> <run_name> <policy_repo_id> <steps>}"
POLICY_REPO_ID="${3:?Usage: $0 <dataset_repo_id> <run_name> <policy_repo_id> <steps>}"
STEPS="${4:?Usage: $0 <dataset_repo_id> <run_name> <policy_repo_id> <steps>}"

# Rough time estimate before kicking off: steps / observed_steps_per_second.
# ACT on a T4 GPU has typically run ~1.0-1.25 steps/s in this project.
echo "Estimated time at 1.1 steps/s: $(( STEPS / 1 / 60 / 66 )) hrs (rough guide only)"

lerobot-train \
  --dataset.repo_id="${DATASET_REPO_ID}" \
  --policy.type=act \
  --output_dir="outputs/train/${RUN_NAME}" \
  --job_name="${RUN_NAME}" \
  --policy.device=cuda \
  --wandb.enable=true \
  --policy.repo_id="${POLICY_REPO_ID}" \
  --batch_size=8 \
  --steps="${STEPS}"
