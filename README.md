# LeRobot Imitation Learning

An end-to-end robotics project where I 3d-printed, assembled, and trained an **SO-101 robotic arm to learn pick-and-place tasks from human demonstrations** using Hugging Face LeRobot and Action Chunking Transformers (ACT).

Instead of programming the robot's movements by hand, I teleoperate a leader arm, record camera observations and joint states, train a policy on those demonstrations, and deploy the learned behavior back onto the physical robot.

## Demo

https://github.com/user-attachments/assets/005a8202-a304-4f32-bef0-fc3942e6008d


https://github.com/user-attachments/assets/2339047d-0e52-4e68-af36-4561a2850961


<img width="5712" height="4284" alt="IMG_2798" src="https://github.com/user-attachments/assets/69f8454b-7bfa-4c04-a7fc-7b983b837273" />

## The Main Idea

The goal was to understand the full imitation-learning pipeline on real hardware:

> **Demonstrate the task → collect data → train a policy → deploy it to the robot → analyze failures → improve the data**

```text
Human teleoperation
        │
        ▼
Leader SO-101 Arm
        │
        ▼
Camera + Joint States
        │
        ▼
Demonstration Dataset
        │
        ▼
ACT Policy Training
        │
        ▼
Follower SO-101 Arm
        │
        ▼
Autonomous Task Execution
```

This project covers the entire process rather than only model training: hardware assembly, calibration, data collection, GPU training, policy deployment, and real-world debugging.

## What I Built

### Physical Robot Setup

- 3D-printed **SO-101 leader and follower arms**
- Feetech serial-bus servos
- Leader arm for teleoperated demonstrations
- Follower arm for autonomous policy execution
- Top-down webcam capturing visual observations at **1280×720, 30 FPS**
- Local inference and rollout on Mac using MPS

### Demonstration Collection

I control the leader arm while LeRobot records:

- camera observations
- robot joint states
- actions from the teleoperated arm

Each demonstration becomes an episode in the training dataset.

This makes the training data reflect how I would physically perform the task rather than relying on manually programmed trajectories.

### Policy Training

I trained **Action Chunking Transformer (ACT)** policies on the recorded demonstrations using Google Colab and a T4 GPU.

ACT learns chunks of robot actions from the visual observations and robot state, allowing the follower arm to reproduce the demonstrated behavior autonomously.

## Training Iterations

I treated data collection as an iterative engineering problem rather than assuming more training would automatically solve failures.

| Iteration | Demonstrations | Goal | Result |
| --- | ---: | --- | --- |
| Pipeline test | 5 episodes | Grab the blue cube | Validated the full record → train → rollout pipeline |
| V1 | 30 episodes | Put the blue cube in a box | Learned the task but sometimes undershot the target |
| V2 | 50 episodes | Improve cube-to-box placement | Added distance variation to improve robustness |

The first larger policy could perform the basic behavior, but it struggled when the object's distance differed from the demonstrations.

Instead of only retraining the same data, I changed the **data-collection strategy** by recording the cube at more varied starting distances and positions.

That was one of the biggest lessons from the project:

> **For imitation learning, better demonstrations can matter as much as the model itself.**

## Development Workflow

```text
1. Build + calibrate robot
          ↓
2. Teleoperate task
          ↓
3. Record demonstrations
          ↓
4. Inspect dataset
          ↓
5. Train ACT policy on GPU
          ↓
6. Deploy policy to physical arm
          ↓
7. Observe failure cases
          ↓
8. Improve demonstrations
          ↓
9. Retrain
```

## Tech Stack

**Robotics**
- SO-101 leader/follower arms
- Feetech servos
- Hugging Face LeRobot
- Teleoperation

**Machine Learning**
- PyTorch
- Action Chunking Transformer (ACT)
- Imitation learning
- Computer vision

**Training & Compute**
- Google Colab
- NVIDIA T4 GPU
- Kaggle
- Apple MPS

**Vision & Data**
- OpenCV-compatible webcam
- Camera observations
- Joint-state data
- LeRobot datasets

**Hardware**
- 3D printing
- Serial-bus servos
- Physical robot calibration

## What I Learned

The hardest part of this project wasn't getting a model to train. It was getting a learned policy to work reliably on **real hardware**.

A few things stood out:

- **Training data quality matters enormously.** A policy can reproduce the demonstrations well while still failing when the real-world setup changes slightly.
- **Failure cases should guide the next dataset.** When the arm undershot objects at different distances, I changed the demonstrations rather than blindly increasing training time.
- **Small physical differences matter.** Camera placement, object position, calibration, and robot geometry all affect policy behavior.
- **Robotics is a full pipeline problem.** Hardware, data collection, ML training, deployment, and debugging all have to work together.
- **Real-world ML is iterative.** Training a model once was only the beginning; evaluating failures and improving the dataset became the more interesting part of the project.

This project gave me hands-on experience taking an ML system all the way from **human demonstrations to autonomous behavior on a physical robot**.

## Hardware

| Component | Setup |
| --- | --- |
| Robot | SO-101 leader + follower |
| Structure | 3D-printed parts |
| Servos | Feetech serial-bus servos |
| Camera | Top-down webcam |
| Camera Input | 1280×720 @ 30 FPS |
| Training | Google Colab / NVIDIA T4 |
| Local Rollout | Mac / MPS |

## Documentation

I kept more detailed notes for anyone interested in reproducing the project or seeing the development process:

- [**Setup Guide**](docs/setup.md) — environment, dependencies, and hardware bring-up
- [**Recording Guide**](docs/recording.md) — collecting demonstration episodes
- [**Training Guide**](docs/training.md) — training policies on Google Colab
- [**Rollout Guide**](docs/rollout.md) — deploying a trained policy to the robot
- [**Troubleshooting**](docs/troubleshooting.md) — problems I encountered and how I fixed them
- [**Build Log**](docs/build-log.md) — chronological development notes and photos

## Example Dataset

A sample recorded episode is available on Hugging Face:

[**View a recorded blue-cube episode →**](https://huggingface.co/datasets/andythetechnerd/blue-cube-in-box-50)

## Repository Structure

```text
.
├── README.md
├── scripts/     # Commands for recording, training, and rollout
├── docs/        # Setup guides, troubleshooting, and build log
└── media/       # Photos of the physical robot setup
```

## Status

The full **teleoperate → record → train → deploy** pipeline is working on the physical SO-101 arm.

I'm continuing to experiment with demonstration diversity and policy robustness, and I'll add a full demo here soon.

## Acknowledgments

Built using [Hugging Face LeRobot](https://github.com/huggingface/lerobot).

https://github.com/user-attachments/assets/a1fab0df-cbad-408e-aed8-67c25a307aa7

