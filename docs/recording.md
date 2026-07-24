# Recording demonstrations

Demonstrations are collected via teleoperation: the leader arm is moved by
hand, and the follower arm mirrors it while `lerobot-record` logs joint
states, actions, and camera frames.

## Basic command

```bash
lerobot-record \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem5B140334811 \
    --robot.id=waldo_follower_arm \
    --robot.cameras="{ front: {type: opencv, index_or_path: 0, width: 1280, height: 720, fps: 30}}" \
    --teleop.type=so101_leader \
    --teleop.port=/dev/tty.usbmodem5B141151041 \
    --teleop.id=waldo_leader_arm \
    --display_data=true \
    --dataset.repo_id=<username>/<dataset-name> \
    --dataset.num_episodes=<N> \
    --dataset.single_task="<task description>" \
    --dataset.streaming_encoding=true \
    --dataset.encoder_threads=2 \
    --dataset.episode_time_s=25 \
    --dataset.reset_time_s=10
```

`--display_data=true` opens a Rerun viewer to sanity-check joint traces and
the live camera feed while recording.

## Data collection lessons learned

### 1. Randomize object position on *every* episode

Don't record repeated demonstrations at the same fixed spot — the policy
needs positional diversity to generalize. Move the target object to a
genuinely different position before every single episode, covering:

- Left / right / center
- **Near / mid / far from the arm base** (see distance note below)
- Corners and edges of the reachable workspace, not just the comfortable middle

Avoid systematically sweeping in one direction across episodes (e.g. always
moving left-to-right) — this can teach a spurious positional/temporal bias
tied to episode order rather than true generalization. True random jumps
are better than a smooth sweep.

### 2. Distance variation matters more than it looks

With a single top-down RGB camera, the policy has no direct depth signal —
distance has to be inferred from indirect 2D visual cues (apparent size,
position in frame). This is inherently harder to learn than left/right
positioning.

**Symptom observed:** first policy (30 episodes, less deliberate distance
variation) consistently *undershot* — reaching short of the cube more often
than missing left/right. Second dataset (50 episodes) was recorded with
explicit near/mid/far variation to address this directly.

### 3. Multi-object / color-discrimination tasks need distractors present

If training toward a task like "put the orange cube in the orange box" where
a similar-but-wrong object (e.g. a blue cube) will be present at inference
time, **include that distractor object in every recorded episode**, in a
randomized position, and demonstrate ignoring it. If the model never sees a
distractor during training, it has no way to learn that color/identity
matters, and will grab whatever's nearest instead.

### 4. Episode timing

- Increase `--dataset.reset_time_s` if you need more time to reposition
  objects between episodes (10s was comfortable; default is much shorter)
- Increase `--dataset.episode_time_s` for tasks with more sub-steps (e.g. a
  full two-object sort needs meaningfully longer than a single pick-place)

## Environment / lighting notes

- A glossy/reflective work surface produced a bright glare hotspot in the
  camera feed — switched to a matte gray mat, which eliminated it entirely
- Even, non-glaring lighting made the target object's color/contrast much
  more consistent across the frame

## Verifying a recording

After a session, sanity-check the dataset on the Hub:

```
https://huggingface.co/datasets/<username>/<dataset-name>
```

`meta/info.json` on that page confirms `total_episodes`, `total_frames`, and
`total_tasks` match what was actually recorded. Episodes can also be
inspected visually via the LeRobot dataset visualizer:

```
https://huggingface.co/spaces/lerobot/visualize_dataset?path=/<username>/<dataset-name>/episode_0
```
