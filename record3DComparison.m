%% Export one actual Multibody Explorer video per MATLAB command.
% Set videoTrial and videoAgent in the Command Window before running.
if ~exist('videoTrial', 'var'), videoTrial = 5; end
if ~exist('videoAgent', 'var'), videoAgent = 'baseline'; end
repoDir = fileparts(mfilename('fullpath'));
addpath(repoDir);
runDir = fullfile(repoDir, 'runs', '20261126_202331_dampingArm_pm10pct');
baselineFile = fullfile(repoDir, '..', '..', 'lab6a', ...
    'EECS128_RL_Lab_Rotary_Inverted_Pendulum_Swingup-main', 'Outout', 'experiment_1.mat');
trainedFile = fullfile(runDir, 'checkpoints', 'Agent500.mat');
results = readtable(fullfile(runDir, 'evaluation', 'evaluation_results.csv'));
videoDir = fullfile(runDir, 'evaluation', 'multibody_3d_iso');
if ~isfolder(videoDir), mkdir(videoDir); end

% Match trainingScript.m and evaluateAgents.m exactly.
q1 = 1; q2 = 1; q3 = 0.01; q4 = 0.01; q5 = 2; q6 = 20;
theta_limit = pi/2; volt_limit = 6; Ts = 0.01;
motorResistance = 0.22; dampingArm = 0.25;
dampingPendulum = 0.0007; armCoulomb = 1e-6;
armBreakaway = armCoulomb; velTau = 0.05;
theta0 = 0; phi0 = pi; dtheta0 = 0; dphi0 = 0;

mdl = 'rotpen_rl';
load_system('QuanserQube');
set_param('QuanserQube', 'Lock', 'off');
set_param('QuanserQube/Qube servo/Pendulum Physical Model/Revolute Joint', ...
    'DampingCoefficient_conf', 'runtime');
set_param('QuanserQube', 'Lock', 'on');
open_system(mdl);
set_param(mdl, 'SimulationMode', 'accelerator', 'FastRestart', 'off', ...
    'SimMechanicsOpenEditorOnUpdate', 'on');
env = rlSimulinkEnv(mdl, [mdl '/RL Agent'], rlNumericSpec([7 1]), ...
    rlNumericSpec([1 1], UpperLimit=1, LowerLimit=-1));
simOpts = rlSimulationOptions(MaxSteps=round(5/Ts));

pick = strcmp(results.agent, 'baseline') & results.trial == videoTrial ...
    & abs(results.dampingArm - 0.25) < 1e-9;
assert(nnz(pick) == 1, 'Expected one baseline row for trial %d.', videoTrial);
thetaStart = results.theta0(pick);
phiStart = results.phi0(pick);
if strcmp(videoAgent, 'baseline')
    data = load(baselineFile, 'agent');
    agent = data.agent;
else
    assert(strcmp(videoAgent, 'dampingArm_pm10pct'), 'Unknown videoAgent.');
    data = load(trainedFile, 'saved_agent');
    agent = data.saved_agent;
end
agent.UseExplorationPolicy = false;
env.ResetFcn = @(in) resetCase(in, thetaStart, phiStart, 0.25);
fprintf('Simulating 3D %s, trial %d...\n', videoAgent, videoTrial);
sim(agent, env, simOpts);
videoBase = fullfile(videoDir, sprintf('simulation_3d_%s_d0.250_trial%d', ...
    videoAgent, videoTrial));
smwritevideo(mdl, videoBase, VideoFormat='mpeg-4', FrameRate=30);
fprintf('MP4 export queued: %s.mp4\n', videoBase);

function in = resetCase(in, theta, phi, damping)
in = setVariable(in, 'theta0', theta);
in = setVariable(in, 'phi0', phi);
in = setVariable(in, 'dtheta0', 0);
in = setVariable(in, 'dphi0', 0);
in = setVariable(in, 'dampingArm', damping);
end
