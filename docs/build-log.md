# Build log

A chronological journal of the project.

## Hardware assembly

Leader and follower SO-101 arms assembled from 3D-printed parts and Feetech
serial bus servos.

![3D printed SO-101 parts, sorted and ready for assembly](../media/SO101-3d-printed-parts.jpeg)

Full setup once assembled — follower arm (left, on the recording mat) and
leader arm (foreground) connected to the Mac for teleoperation:

![Full imitation learning setup](../media/imitation-learning-setup.jpeg)

## Pipeline validation (smoke test)

- Recorded 5 episodes of "grab the blue cube" (`record-test` dataset) purely
  to confirm the record → train → rollout pipeline worked end to end
- Trained ACT for 2,000 steps on Colab — not intended to produce a good
  policy, just to validate the mechanics
- Confirmed rollout executed without crashing

## First real task: "put the blue cube in the box"

- Fixed a camera glare problem by switching from a glossy wood surface to a
  matte gray mat
- Recorded 30 episodes with the box in a fixed position, cube position
  randomized per episode
- Trained ACT for 10,000 steps — loss curve converged (flattened) well
  before the run ended, indicating the dataset itself was the limiting
  factor rather than step count
- **Result:** policy generally located and approached the cube correctly,
  but consistently *undershot* — reaching short of the cube more often than
  missing left/right. Diagnosed as a depth-estimation limitation inherent
  to a single top-down RGB camera (no direct depth cues, unlike stereo or
  angled views).

## Second iteration: adding distance variation

- Re-recorded 50 episodes of the same task, this time deliberately varying
  the cube's distance from the arm base (near/mid/far) on every episode,
  not just left/right position
- Trained ACT for 15,000 steps on the larger dataset
- Sample recorded episode:
  [view on the LeRobot dataset visualizer](https://huggingface.co/spaces/lerobot/visualize_dataset?path=%2FAndy2435%2Fblue-cube-in-box-50_20260724_142538%2Fepisode_0)
- *(Results pending — update this section once rollout is evaluated.)*

## Planned next steps

- Evaluate whether the 50-episode dataset improved distance/undershoot
  accuracy compared to the 30-episode policy
- Consider adding a second, angled camera for genuine depth/parallax cues
  if the single-camera undershoot issue persists
- Extend to a two-color sorting task ("orange cube → orange box, blue cube
  → blue box"), which will require:
  - Both target and distractor objects present in every recorded episode
  - Separate task strings per color (`"Put the orange cube in the orange
    box"` / `"Put the blue cube in the blue box"`)
  - A larger dataset (targeting 80-100 episodes total, 40-50 per color)
- Longer-term: explore a single "sort everything" behavior that handles
  both objects within one continuous episode, rather than requiring the
  task to be specified per rollout
