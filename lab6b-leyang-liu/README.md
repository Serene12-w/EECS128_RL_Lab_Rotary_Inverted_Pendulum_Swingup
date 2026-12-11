# Lab 6b: Three-Parameter Domain Randomization — Leyang Liu

Leyang Liu (刘乐阳) supplied this Lab 6b implementation and its trained hardware policy. His individual investigation randomized the motor resistance, arm damping, and pendulum damping at the start of each SAC training episode, then compared the resulting agent with his Lab 6a Run 1 baseline under model mismatch. The team used `policy_DR.mat` for the final hardware run; this package does not contain measured hardware outcomes.

| Parameter | Nominal value | Training range |
| --- | ---: | ---: |
| `motorResistance` | 0.22 | 0.7–1.3 × nominal |
| `dampingArm` | 0.25 | 0.5–1.5 × nominal |
| `dampingPendulum` | 0.0007 | 0.5–1.5 × nominal |

## Files and provenance

- `trainingScript_DR.m`, `dr_common_setup.m`, `drResetFcn.m`, and `makePhysicalParamsRuntime.m`: train the randomized agent. The setup function changes the model instance in memory to make the three parameters tunable; it does not require committing a modified model.
- `checkDomainRandomization.m`, `fixedResetFcn.m`, and `extractEpisode.m`: check that parameter changes affect simulated trajectories.
- `evaluate_robustness.m` and `computeMetrics.m`: compare the baseline and randomized agents, reporting success, time to upright, termination, reward, and action smoothness.
- `policy_1.mat`: Lab 6a Run 1 baseline policy used by the supplied comparison.
- `experiment_1.mat`: Lab 6a Run 1 baseline agent used by the simulation evaluation.
- `experiment_DR.mat`: Leyang's saved SAC agent after three-parameter domain-randomized training; this is the agent used for the supplied Lab 6b comparison.
- `policy_DR.mat`: Leyang's saved policy for the hardware Policy block (about 245 KB).

The nine MATLAB source files, the baseline files, the trained randomized agent, and the randomized hardware policy are included as the necessary Lab 6b comparison/deployment artifacts. The baseline files were copied from the team's Lab 6a report folder; `experiment_DR.mat` and `policy_DR.mat` were copied from Leyang's supplied Lab 6b package. Other generated Lab 6a experiments, figures, and videos are omitted here. This directory uses the repository-root `rotpen_rl.slx`, `QuanserQube.slx`, `rotpen_hardware.slx`, and `setup_hardware.m`. The first two are the original simulation model and plant library; the hardware model and setup are shared Lab 6a assets. Leyang's package contained a saved `rotpen_rl.slx` with run-time parameter settings, but `makePhysicalParamsRuntime.m` applies those settings in memory to the unmodified root model. Do not save the model when MATLAB prompts on close if you want to preserve the original file.

## Reproduce or deploy

Start MATLAB with the repository root as the current folder:

```matlab
addpath(fullfile(pwd, "lab6b-leyang-liu"))
trainingScript_DR
```

Training produces `experiment_DR.mat` and a new `policy_DR.mat` in the current folder, plus a training curve and simulation video. It takes substantial time. The repository already includes Leyang's supplied `experiment_DR.mat`, so the comparison can be rerun without retraining. For the original sanity check and evaluation, the included `experiment_1.mat` is the team's Lab 6a Run 1 baseline. Run `checkDomainRandomization`; then run `evaluate_robustness`. The included `policy_1.mat` is the matching baseline policy for Policy-block deployment. The saved `policy_DR.mat` is for hardware deployment and does not replace `experiment_DR.mat` for simulation evaluation. Using a different Lab 6a baseline can change the comparison.

On the lab computer, from the repository root:

```matlab
setup_hardware
set_param("rotpen_hardware/Policy", "MATFile", ...
    fullfile(pwd, "lab6b-leyang-liu", "policy_DR.mat"))
```

Use the hardware model's balance mode first, then swing-up mode, and keep its existing 6 V and π/2 limits. The policy depends on the Quanser QUBE and QUARC setup described in the root README.

## Supplied simulation result

Leyang's original evaluation used the same ten initial states for each agent under eight parameter conditions. It defined success as avoiding early termination and holding the pendulum within 0.2 rad of upright throughout the final second. The supplied `robustness_summary.csv` reported 10/10 successes for each agent at nominal parameters; at motor resistance ×0.5, the baseline had 9/10 and the randomized agent 10/10; all remaining tested conditions were 10/10 for both. His agent often took longer to reach upright, so the supplied results do not show an overall simulation advantage. These numbers are transcribed from the supplied summary; the simulations have not been rerun for this repository.
