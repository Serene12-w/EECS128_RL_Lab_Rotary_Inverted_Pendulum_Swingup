%% Export one actual Multibody Explorer video per MATLAB command.
% Set videoTrial and videoAgent in the Command Window before running.
if ~exist('videoTrial', 'var'), videoTrial = 5; end
if ~exist('videoAgent', 'var'), videoAgent = 'baseline'; end
repoDir = fileparts(mfilename('fullpath'));
addpath(repoDir);
resultsDir = fullfile(repoDir, 'results', 'lab6b_dampingArm_pm10pct');
baselineFile = fullfile(resultsDir, 'agents', 'baseline_experiment_1.mat');
trainedFile = fullfile(resultsDir, 'agents', 'Agent500.mat');
motorFile = fullfile(repoDir, 'results', 'lab6b_motorResistance_pm10pct', 'Agent500.mat');
jointFile = fullfile(repoDir, 'results', 'lab6b_joint_pm10pct', 'Agent500.mat');
results = readtable(fullfile(resultsDir, 'evaluation', 'evaluation_results.csv'));
videoDir = fullfile(repoDir, 'runs', 'multibody_3d_iso_recreated');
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
set_param('QuanserQube/Qube servo/DC Motor model/DC Motor', 'Ra_conf', 'runtime');
set_param('QuanserQube/Qube servo/DC Motor model/Simulink-PS Converter2', ...
    'FilteringAndDerivatives', 'zero');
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
elseif strcmp(videoAgent, 'dampingArm_pm10pct')
    data = load(trainedFile, 'saved_agent');
    agent = data.saved_agent;
elseif strcmp(videoAgent, 'motor_only')
    data = load(motorFile, 'saved_agent');
    agent = data.saved_agent;
elseif strcmp(videoAgent, 'joint')
    data = load(jointFile, 'saved_agent');
    agent = data.saved_agent;
else
    error('Unknown videoAgent: %s', videoAgent);
end
agent.UseExplorationPolicy = false;
env.ResetFcn = @(in) resetCase(in, thetaStart, phiStart, 0.25, 0.22);
fprintf('Simulating 3D %s, trial %d...\n', videoAgent, videoTrial);
sim(agent, env, simOpts);
videoBase = fullfile(videoDir, sprintf('simulation_3d_%s_d0.250_trial%d', ...
    videoAgent, videoTrial));
smwritevideo(mdl, videoBase, VideoFormat='mpeg-4', FrameRate=30);
fprintf('MP4 export queued: %s.mp4\n', videoBase);

function in = resetCase(in, theta, phi, damping, resistance)
in = setVariable(in, 'theta0', theta);
in = setVariable(in, 'phi0', phi);
in = setVariable(in, 'dtheta0', 0);
in = setVariable(in, 'dphi0', 0);
in = setVariable(in, 'dampingArm', damping);
in = setVariable(in, 'motorResistance', resistance);
end
