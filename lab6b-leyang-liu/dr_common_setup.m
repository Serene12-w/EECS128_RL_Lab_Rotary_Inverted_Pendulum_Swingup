%% Shared setup for the Lab 6b domain-randomization experiments
% Defines the same constants as the Lab 6a baseline (Run 1, default
% parameters), opens rotpen_rl, makes the physical parameters run-time
% tunable and creates the RL environment. Called by trainingScript_DR.m,
% checkDomainRandomization.m and evaluate_robustness.m.

% --- Reward weights: Lab 6a defaults, identical to baseline Run 1 ---
q1 = 1;      % theta angle error
q2 = 1;      % phi angle error
q3 = 0.01;   % theta velocity
q4 = 0.01;   % phi velocity
q5 = 2;      % control action
q6 = 20;     % control action changes

% --- Episode settings (same as Lab 6a) ---
episodeDuration = 5;                 % s
Ts = 0.01;                           % sample time (s)
maxSteps = ceil(episodeDuration/Ts);

% --- Safety limits (DO NOT CHANGE) ---
theta_limit = pi/2;
volt_limit = 6;

% --- Nominal physical parameters (same as Lab 6a) ---
motorResistance = 0.22;
dampingArm = 0.25;
dampingPendulum = 0.0007;
armCoulomb = 1e-6;
armBreakaway = armCoulomb;
velTau = 0.05;
nominal = struct("motorResistance", motorResistance, ...
                 "dampingArm", dampingArm, ...
                 "dampingPendulum", dampingPendulum);

% --- Initial conditions (overwritten by the reset functions) ---
theta0 = 0; phi0 = pi; dtheta0 = 0; dphi0 = 0;

% --- Model ---
mdl = "rotpen_rl";
open_system(mdl);
set_param(mdl, 'SimulationMode', 'accelerator');
makePhysicalParamsRuntime(mdl);
set_param(mdl, 'FastRestart', 'on');

% --- Environment (same spaces as Lab 6a) ---
obsInfo = rlNumericSpec([7 1]);  % [sin th, cos th, dth, sin phi, cos phi, dphi, u_prev]
actInfo = rlNumericSpec([1 1], UpperLimit=1, LowerLimit=-1);
agentBlk = mdl + "/RL Agent";
env = rlSimulinkEnv(mdl, agentBlk, obsInfo, actInfo);
