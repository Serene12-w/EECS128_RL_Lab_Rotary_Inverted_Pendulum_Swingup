# EECS128 Lab 6: Reinforcement Learning for Rotary Inverted Pendulum

Train a Soft Actor-Critic (SAC) agent to swing up and balance the Quanser rotary inverted pendulum.

## Lab 6b contributions and comparison

This repository keeps the Lab 6b investigations separate. The existing files at the repository root document **Xinyue Zhang's** arm-damping study. [Leyang Liu's Lab 6b files](lab6b-leyang-liu/README.md) and [Hongtai Wang's Pre-Lab package](lab6b-hongtai-wang/README.md) are in their own directories; Leyang's trained `policy_DR.mat` was used for the team's final hardware run. The source models and hardware setup are shared, not attributed to either Lab 6b contribution.

| | Xinyue Zhang (repository root) | Leyang Liu (`lab6b-leyang-liu/`) | Hongtai Wang (`lab6b-hongtai-wang/`) |
| --- | --- | --- | --- |
| Question | Does randomizing arm damping improve swing-up robustness? | Does randomizing three physical parameters improve robustness to model mismatch? | Does fine-tuning with arm-damping variation improve held-out balance? |
| Training variation | `dampingArm`: 0.25 ±10% | `motorResistance`: ±30%; `dampingArm` and `dampingPendulum`: ±50% | Fine-tuning for 60 episodes; `dampingArm`: 0.20–0.30 |
| Evaluation | Paired agents across arm-damping values and initial states | Lab 6a baseline versus domain-randomized agent across eight parameter conditions, ten initial states each | Matched seeds across seven damping values; fixed and randomized agents |
| Saved artifact | Trained agent: `results/lab6b_dampingArm_pm10pct/agents/Agent500.mat` | Hardware Policy block data: `lab6b-leyang-liu/policy_DR.mat` | Agents, CSV results, comparison figure and simulation video: `lab6b-hongtai-wang/` |

In Xinyue's aligned 45-condition simulation comparison, the baseline succeeded in 45/45 cases and the randomized policy in 44/45. In Leyang's supplied 80-condition comparison, both policies succeeded at nominal parameters (10/10 each); at half nominal motor resistance the baseline succeeded in 9/10 and his randomized policy in 10/10, while both succeeded in all other tested conditions. Hongtai's independent 70-trial comparison reported final balance of 66/70 for the fixed fine-tuned agent and 68/70 for the randomized fine-tuned agent; outside the training interval the counts were 39/40 and 40/40. These studies used different training protocols, baseline agents, parameter sets, initial states, and success definitions, so their success counts are **not a head-to-head ranking**. Neither set of simulation results establishes a general hardware advantage. No measured hardware success rate is included here.

## Lab 6b: Arm Damping Domain Randomization

### PL1: Objective and Prediction

The question is whether training with uncertain arm damping makes swing-up and upright holding more reliable when the simulated damping changes. The Lab 6a SAC policy is the baseline. The prediction was that the randomized policy would be more robust away from the nominal arm damping of 0.25 N m s/rad. We compare both policies on paired initial states and the same model at three damping values.

### PL2: Individual Design and Implementation

In `trainingScript.m`, `localResetFcn` now samples `dampingArm` independently each episode from 0.225 to 0.275 N m s/rad (nominal 0.25 ±10%). The Simscape joint damping is set to a runtime parameter so the sampled value takes effect without changing the model file. The SAC architecture, reward weights, and 6 V / π/2 safety limits remain at their starter settings. Training runs for 500 episodes, saves an agent checkpoint every 50 episodes, and writes a timestamped run directory containing training statistics and an editable `.fig` plus `.png` reward curve. `evaluateAgents.m` and `record3DComparison.m` provide paired evaluation and native Multibody Explorer recordings. The submitted policy is `Agent500.mat`; the intermediate checkpoints remain local.

### PL3: Simulation Results

Both agents were tested with exploration disabled for 5 seconds on the **same five initial states** at each arm damping value. Success means entering upright ±15° by 2 seconds and staying within that range until the end. These are 15 parameter/initial-state combinations per agent, not 15 distinct initial states.

| Arm damping (N m s/rad) | Lab 6a baseline | Randomized policy |
| --- | ---: | ---: |
| 0.225 | 5/5 | 5/5 |
| 0.250 | 5/5 | 4/5 |
| 0.275 | 5/5 | 5/5 |
| **Total** | **15/15** | **14/15** |

The randomized policy did not outperform the baseline under these test conditions. This small test only covers the training damping range; it does not establish performance outside that range or on hardware. Trial 1 shows both agents succeeding, while trial 5 at nominal damping shows the baseline succeeding and the randomized policy reaching sustained upright too late (2.61 seconds).

### Initial Outside-Range Pilot (Five Starts)

An initial pilot at 0.20 and 0.30 N m s/rad (nominal 0.25 ±20%) found 10/10 successes for each agent. Its [table and 20 angle traces](results/lab6b_dampingArm_pm10pct/evaluation_out_of_range/evaluation_results.csv) remain archived; the expanded comparisons below use more initial states.

### Aligned and Expanded Swing-up Comparison

To align with the original 15-case format, we tested damping 0.20, 0.25, and 0.30 with five paired initial states per value. We then repeated that complete 15-case evaluation for initial-state seeds 1 and 2. Across the three seeds there are **15 distinct initial states**, each tested at all three damping values: **45 parameter/initial-state conditions per agent** (90 simulations total). Seed 0 reproduces the earlier five starts. The agents, 5-second simulation, and success definition were unchanged.

| Arm damping (N m s/rad) | Baseline success | Randomized success | Baseline mean sustained entry | Randomized mean sustained entry |
| --- | ---: | ---: | ---: | ---: |
| 0.20 (outside training range) | 15/15 | 15/15 | 1.14 s | 1.42 s |
| 0.25 (nominal) | 15/15 | 14/15 | 1.43 s | 1.55 s |
| 0.30 (outside training range) | 15/15 | 15/15 | 1.46 s | 1.37 s |
| **All conditions** | **45/45** | **44/45** | | |

The entry-time means include all runs, including the randomized policy's 2.61-second late entry at nominal damping, which failed the 2-second success threshold. At 0.30, the randomized policy entered sustained upright earlier in 14 of 15 paired cases (0.09 s faster on average); at 0.20 it was 0.28 s slower on average. These simulations do not show an overall swing-up or outside-range robustness advantage over the Lab 6a baseline. They test one trained policy of each type and 15 initial states, so broader behavior and hardware performance remain uncertain.

![Success rate and sustained-entry time across three initial-state seeds](results/lab6b_dampingArm_pm10pct/evaluation_extended/extended_summary.png)

[Combined 90-row results](results/lab6b_dampingArm_pm10pct/evaluation_extended/combined_results.csv) · [Six-row summary](results/lab6b_dampingArm_pm10pct/evaluation_extended/summary_by_damping.csv) · [Editable MATLAB figure](results/lab6b_dampingArm_pm10pct/evaluation_extended/extended_summary.fig). The `evaluation_extended/seed0`, `seed1`, and `seed2` folders contain each 15-case run's table, 30 angle traces, and success-rate FIG/PNG.

### Wider Outside-Range Damping Stress Test

We preselected four more symmetric values, 0.175 and 0.325 (±30%) plus 0.15 and 0.35 (±40%), before running the tests. Combined with the earlier ±20% results, this gives **six values outside the 0.225–0.275 training interval**. Each value was tested on the same 15 paired initial states (seeds 0–2), with the same agents and success rule. The ±30% and ±40% points are simulation stress tests, not a measured hardware parameter range.

| Arm damping (N m s/rad) | Baseline success | Randomized success | Baseline mean sustained entry | Randomized mean sustained entry |
| --- | ---: | ---: | ---: | ---: |
| 0.150 | 15/15 | 14/15 | 0.99 s | 1.62 s |
| 0.175 | 15/15 | 14/15 | 0.97 s | 1.52 s |
| 0.200 | 15/15 | 15/15 | 1.14 s | 1.42 s |
| 0.300 | 15/15 | 15/15 | 1.46 s | 1.37 s |
| 0.325 | 15/15 | 15/15 | 1.46 s | 1.39 s |
| 0.350 | 15/15 | 15/15 | 1.41 s | 1.36 s |
| **All outside-range conditions** | **90/90** | **88/90** | | |

The randomized agent was modestly faster at higher damping, with equal success rates there. At lower damping it was slower on average and had two late entries that failed the 2-second criterion. Thus the complete six-value comparison does **not** support an overall robustness advantage over the baseline. Mean sustained-entry times include late entries; they are descriptive results for these 15 initial states, not estimates of hardware performance.

![Six outside-range damping values: success and sustained-entry time](results/lab6b_dampingArm_pm10pct/evaluation_outside_stress/extended_summary.png)

[Combined 180-row outside-range results](results/lab6b_dampingArm_pm10pct/evaluation_outside_stress/combined_results.csv) · [Summary by damping](results/lab6b_dampingArm_pm10pct/evaluation_outside_stress/summary_by_damping.csv) · [Editable MATLAB figure](results/lab6b_dampingArm_pm10pct/evaluation_outside_stress/extended_summary.fig). The `evaluation_outside_stress/seed0`, `seed1`, and `seed2` folders contain the four new damping values' individual results and all 120 new angle traces. The 0.20 and 0.30 traces are in `evaluation_extended/seed0` through `seed2`.

![Training reward by episode](results/lab6b_dampingArm_pm10pct/training_curve.png)

![Swing-up success rates](results/lab6b_dampingArm_pm10pct/evaluation/success_rates.png)

### View the Saved Evidence

- [Full evaluation table (CSV)](results/lab6b_dampingArm_pm10pct/evaluation/evaluation_results.csv) and [MATLAB table (MAT)](results/lab6b_dampingArm_pm10pct/evaluation/evaluation_results.mat)
- [Training curve (FIG)](results/lab6b_dampingArm_pm10pct/training_curve.fig), [training statistics (MAT)](results/lab6b_dampingArm_pm10pct/training_stats.mat), and [success-rate chart (FIG)](results/lab6b_dampingArm_pm10pct/evaluation/success_rates.fig)
- [3D Multibody comparison, trial 1 (both succeed)](results/lab6b_dampingArm_pm10pct/evaluation/multibody_3d_iso/comparison_3d_d0.250_trial1.mp4)
- [3D Multibody comparison, trial 5 (different outcomes)](results/lab6b_dampingArm_pm10pct/evaluation/multibody_3d_iso/comparison_3d_d0.250_trial5.mp4)
- [Frame from trial 5 at 2 seconds](results/lab6b_dampingArm_pm10pct/evaluation/multibody_3d_iso/comparison_frame2s.png)

The `results/lab6b_dampingArm_pm10pct/evaluation/` folder also contains one pendulum-angle CSV per simulation, the four original 3D recordings, and two angle-trace replays. The two saved agents are in `results/lab6b_dampingArm_pm10pct/agents/`.

### Reproduce

Use MATLAB with Reinforcement Learning Toolbox, Simulink, Simscape, and Simscape Multibody. From the repository folder, run `evaluateAgents` to recompute all 30 simulations from the **included** baseline and trained agents. New CSV, MAT, and FIG/PNG files go to `runs/<timestamp>_evaluation/`; the published evidence is not overwritten. The default initial-state seed is 0, and the default damping values are 0.225, 0.25, and 0.275.

To reproduce the 20 outside-range simulations, set the damping values before running the same script:

```matlab
dampingValues = [0.20 0.30];
evaluateAgents
```

To restore the original three-value evaluation in that MATLAB session, run `clear dampingValues` before `evaluateAgents`.

To reproduce the aligned and expanded comparison, run three 15-case batches, then plot their combined results:

```matlab
dampingValues = [0.20 0.25 0.30];
seedFolders = cell(1,3);
for initialStateSeed = 0:2
    evaluateAgents
    seedFolders{initialStateSeed+1} = outputDir;
end
summaryOutputDir = fullfile(pwd, 'runs', 'extended_summary_reproduced');
selectedDampingValues = dampingValues;
plotExtendedEvaluation
```

This creates the combined CSV files and editable `.fig`/`.png` summary in `summaryOutputDir`. Each batch retains its own CSV/MAT results and 30 angle traces in `seedFolders`.

To reproduce the full six-value outside-range stress test from scratch, use the same loop with `dampingValues = [0.15 0.175 0.20 0.30 0.325 0.35]`, set `selectedDampingValues = dampingValues`, and choose a new `summaryOutputDir`.

To retrain instead, run `trainingScript` from the repository folder. This creates `runs/<timestamp>_dampingArm_pm10pct/` with `checkpoints/Agent50.mat` through `Agent500.mat`, `training_stats.mat`, and `training_curve.fig/.png`. The recorded 500-episode run took about 5 hours 20 minutes on the local machine; runtime depends on hardware. Training a new policy may produce different behavior.

For a new 3D recording, open the model in MATLAB and use an isometric, fitted view in Multibody Explorer (`Shift+7`, then `Space`). Set `videoTrial` to 1 or 5 and `videoAgent` to `'baseline'` or `'dampingArm_pm10pct'`, then run `record3DComparison`. Run each agent separately and wait for its MP4 to finish writing. New MP4s go to `runs/multibody_3d_iso_recreated/`. Use `combine3DVideos.py` with the baseline MP4, trained MP4, and desired output path to recreate a side-by-side comparison (Python with NumPy and OpenCV). The original comparison videos above can be viewed without rerunning MATLAB.

## Train from Scratch (MATLAB Online)

1. Go to [MATLAB Online](https://matlab.mathworks.com/) and log in
2. Upload these files to your workspace:
   - `trainingScript.m`
   - `rotpen_rl.slx`
   - `QuanserQube.slx`
3. Run `trainingScript.m`
4. Allow several hours for the 500-episode run; the measured local run took about 5 hours 20 minutes.

## Training Options

### Tunable Parameters
All modifiable parameters are at the **top of `trainingScript.m`**:
- Reward function weights (`q1`–`q6`)
- Arm damping randomization (`dampingArmVariation`, default ±10% of `dampingArm`)
- Run label (`experimentName`; update it when changing the training design)
- Network architecture and learning rates
- Parallel training toggle

The script samples a new arm damping value at the start of each training episode. Each run creates `runs/<timestamp>_<experimentName>/` with `checkpoints/Agent50.mat`, `Agent100.mat`, etc., plus `training_stats.mat`, an editable `training_curve.fig`, and `training_curve.png`. Full generated runs stay local and are excluded from Git; the selected Lab 6b evidence is copied to `results/`.

### Evaluate Against the Lab 6a Baseline

Run `evaluateAgents` in MATLAB as described in the Lab 6b reproduction steps above. To evaluate different saved agents, edit the two agent paths at the top of that script.

To make a side-by-side 2D replay from those angle traces, run `python renderEvaluationVideo.py <evaluation-folder> --damping 0.25 --trial 1` (requires NumPy and OpenCV). This replay shows the measured pendulum angle; it is separate from the Multibody Explorer animation described below.

For actual 3D Multibody Explorer footage, use `record3DComparison.m` as described above. Use `python combine3DVideos.py <baseline.mp4> <trained.mp4> <comparison.mp4>` to place the two recordings side by side (requires NumPy and OpenCV).

### Visualization
Set `showSimulationDuringTraining = true` to watch the pendulum during training.  
⚠️ This **slows down training significantly**—disable for faster runs.

## After Training

### Save the Agent and Generate the Hardware Policy

```matlab
save("experiment_1.mat","agent","trainingStats")
generatePolicyBlock(agent,MATFileName="policy_1.mat")
```

Repeat with the corresponding experiment number for all three runs.

### Export the Training Curve

```matlab
figure
plot(trainingStats.EpisodeIndex,trainingStats.EpisodeReward)
xlabel("Episode")
ylabel("Episode reward")
grid on
exportgraphics(gcf,"training_curve_1.png",Resolution=300)
```

### Record a Simulation Video

Run the post-training simulation with Multibody Explorer enabled, then create a video from the recorded animation:

```matlab
experience = sim(agent,env,simOpts);
smwritevideo(mdl, "simulation_1", VideoFormat="motion jpeg avi");
system("ffmpeg -y -i simulation_1.avi -c:v libx264 -pix_fmt yuv420p simulation_1.mp4");
```

Alternatively, after simulation, open **Video Creator** in Multibody Explorer, choose the file name and format, and click **Create**.

Repeat the plot and video steps for each experiment. Bring the three experiment MAT files, three policy MAT files, training-curve images, and simulation videos to the lab session.

## Hardware Deployment

⚠️ **CAUTION: Trained agents can be very unstable on real hardware. Always be ready to stop the system immediately.**

### Requirements
- Quanser QUBE-Servo 2 hardware
- `rotpen_hardware.slx` Simulink model
- Trained agent from your experiments

### Running on Hardware

The hardware model (`rotpen_hardware.slx`) supports two operational modes:

1. **Balance Mode**: Activates when the pendulum is already upright
2. **Swing-up Mode**: Agent must swing up the pendulum from the down position and maintain balance

### Deployment Steps

1. On the lab computer, place `setup_hardware.m`, `rotpen_hardware.slx`, and the three policy MAT files in the same folder.

2. Initialize the required hardware-model variables and open the model:
   ```matlab
   setup_hardware
   ```

3. Configure the existing **Policy** block to use the desired policy data file:
   ```matlab
   set_param("rotpen_hardware/Policy","MATFile","policy_1.mat")
   ```
   You can also double-click **Policy** and set **Policy block data MAT file** to `policy_1.mat`.

4. For balance mode, connect the output of the **Balance** switch to the **Hardware** subsystem. For swing-up mode, disconnect that line and connect the output of the **Swing-up** switch instead.

5. Start with balance mode, then build and run the model on the Quanser hardware using QUARC.

6. **Monitor closely** and be prepared to emergency stop if the system becomes unstable.

### Safety Tips
- Start with balance mode to verify basic stability
- Have the stop readily accessible
- Clear the workspace around the pendulum

## Local Installation (Optional)

For faster training on a powerful machine, install MATLAB with these toolboxes:

### Required
| Toolbox | Purpose |
|---------|---------|
| Reinforcement Learning Toolbox | Core RL algorithms and training |
| Simulink | Environment modeling and simulation |
| Simscape Multibody | Mechanical system dynamics (pendulum physics) |
| Simscape Electrical | DC motor modeling |

### Recommended
| Toolbox | Purpose |
|---------|---------|
| Parallel Computing Toolbox | Parallel training (4–8× speedup) |

To enable parallel training, set `useParallelTraining = true` in `trainingScript.m`.

## References

- [MathWorks: Train Agents to Control Quanser QUBE Pendulum](https://www.mathworks.com/help/reinforcement-learning/ug/train-sac-agent-to-control-quanser-qube-pendulum.html)
- [Quanser QUBE-Servo 2 Documentation](https://www.quanser.com/products/qube-servo-2/)
- [MATLAB Reinforcement Learning Toolbox](https://www.mathworks.com/products/reinforcement-learning.html)

