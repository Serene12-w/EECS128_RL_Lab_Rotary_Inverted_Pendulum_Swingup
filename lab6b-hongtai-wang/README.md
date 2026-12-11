# EECS 128 Lab 6B prelab

Hongtai Wang | Fall 2026

Two SAC policies were fine-tuned from the default 500-episode Lab 6A agent. The baseline kept arm damping at 0.25 N·m·s/rad. The experimental policy used one uniform draw from 0.20 to 0.30 per training episode. Each policy trained for 60 episodes with the same reward, initial-angle sequence and SAC settings. Evaluation used matched initial states at seven damping values, including four outside the training range.

Open the prelab PDF for the design and results. The comparison plot and short simulation recording are in `results`. The two trained agents and the common Lab 6A starting agent are in `agents`.

## Re-run the evaluation

Use MATLAB R2025a with Simulink, Simscape, Simscape Multibody, Simscape Electrical and Reinforcement Learning Toolbox. Open MATLAB in the extracted submission folder and run the following commands. They prepare the workspace and load the included models and agents.

```matlab
verify_lab6b_damping
evaluate_lab6b("fixed")
evaluate_lab6b("randomized")
```

Each evaluation writes `evaluation.csv` and `trajectories.csv` to its folder under `results`. Final balance requires a full 5 s run with the pendulum within 15 degrees of upright and at or below 2 rad/s throughout the last 0.5 s. The threshold and comparison are the same for both policies.

To reproduce the two 60-episode fine-tuning runs, first move the two completed agent files to a backup location, then run:

```matlab
train_lab6b("fixed")
train_lab6b("randomized")
```

The training CSV files log each episode's initial angles, damping, reward and step count. Different MATLAB versions and compute hardware can give different training results. To generate native Multibody AVI files for the check-in case, run:

```matlab
record_lab6b("fixed",0.32,20)
record_lab6b("randomized",0.32,20)
```

The packaged comparison video uses a wide view of the same two simulations. The live Explorer camera on a different setup may give different framing.

## Model and limits

The included model files are from the Lab 6A course repository at commit `872edb642be7c657f970a82403010a671ac34de8`. The environment makes arm damping tunable in memory and uses the course 6 V saturation and ±90-degree arm-angle limit. Hardware testing requires the course hardware model and GSI approval. [Lab 6A course repository](https://github.com/YasinSonmez/EECS128_RL_Lab_Rotary_Inverted_Pendulum_Swingup)
