#!/usr/bin/env bash
# Run a trained policy autonomously on the physical follower arm.
#
# Usage:
#   ./rollout.sh <policy_repo_id> "<task description>" [duration_s]
#
# Example:
#   ./rollout.sh Andy2435/blue-cube-policy-v2 "Put the blue cube in the box" 60
#
# Notes:
#   - --task should match (or closely match) the task string used at
#     training time -- ACT conditions on it.
#   - --policy.device=mps is used here for local Mac rollout inference.
#   - --policy.temporal_ensemble_coeff smooths ACT's action-chunk boundary
#     jitter. Do NOT use --inference.type=rtc with ACT -- that's for
#     Pi0/Pi0.5/SmolVLA only and will error out.

set -euo pipefail

POLICY_PATH="${1:?Usage: $0 <policy_repo_id> <task> [duration_s]}"
TASK="${2:?Usage: $0 <policy_repo_id> <task> [duration_s]}"
DURATION="${3:-60}"

lerobot-rollout \
  --strategy.type=base \
  --policy.path="${POLICY_PATH}" \
  --robot.type=so101_follower \
  --robot.port=/dev/tty.usbmodem5B140334811 \
  --robot.id=waldo_follower_arm \
  --robot.cameras="{ front: {type: opencv, index_or_path: 0, width: 1280, height: 720, fps: 30}}" \
  --task="${TASK}" \
  --duration="${DURATION}" \
  --policy.device=mps \
  --policy.temporal_ensemble_coeff=0.01
