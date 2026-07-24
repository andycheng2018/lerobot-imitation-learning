#!/usr/bin/env bash
# Record demonstrations for "put the blue cube in the box".
#
# Usage:
#   ./record_blue_cube_in_box.sh <repo_id> <num_episodes>
#
# Example:
#   ./record_blue_cube_in_box.sh Andy2435/blue-cube-in-box-50 50
#
# Reminder: randomize the cube's position on EVERY episode — vary
# near/mid/far distance from the arm base, not just left/right.

set -euo pipefail

REPO_ID="${1:?Usage: $0 <repo_id> <num_episodes>}"
NUM_EPISODES="${2:?Usage: $0 <repo_id> <num_episodes>}"

lerobot-record \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem5B140334811 \
    --robot.id=waldo_follower_arm \
    --robot.cameras="{ front: {type: opencv, index_or_path: 0, width: 1280, height: 720, fps: 30}}" \
    --teleop.type=so101_leader \
    --teleop.port=/dev/tty.usbmodem5B141151041 \
    --teleop.id=waldo_leader_arm \
    --display_data=true \
    --dataset.repo_id="${REPO_ID}" \
    --dataset.num_episodes="${NUM_EPISODES}" \
    --dataset.single_task="Put the blue cube in the box" \
    --dataset.streaming_encoding=true \
    --dataset.encoder_threads=2 \
    --dataset.episode_time_s=25 \
    --dataset.reset_time_s=10
