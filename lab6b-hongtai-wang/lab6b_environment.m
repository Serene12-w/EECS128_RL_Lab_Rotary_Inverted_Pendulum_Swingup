function [env, mdl] = lab6b_environment(root)
%LAB6B_ENVIRONMENT Load the course plant with run-to-run arm damping.
addpath(fullfile(root, 'models'));
mdl = 'rotpen_rl';
load_system(fullfile(root, 'models', 'QuanserQube.slx'));
library = 'QuanserQube';
joint = [library '/Qube servo/Pendulum Physical Model/Revolute Joint'];
set_param(library, 'Lock', 'off');
set_param(joint, 'DampingCoefficient_conf', 'runtime');
set_param(library, 'Lock', 'on');
load_system(fullfile(root, 'models', 'rotpen_rl.slx'));
set_param(mdl, 'SimulationMode','accelerator', ...
    'SimMechanicsOpenEditorOnUpdate','off');
ws = get_param(mdl,'ModelWorkspace');
parameters = struct('q1',1,'q2',1,'q3',0.01,'q4',0.01,'q5',2,'q6',20, ...
    'theta_limit',pi/2,'volt_limit',6,'Ts',0.01,'motorResistance',0.22, ...
    'dampingArm',0.25,'dampingPendulum',0.0007,'armCoulomb',1e-6, ...
    'armBreakaway',1e-6,'velTau',0.05,'theta0',0,'phi0',pi,'dtheta0',0,'dphi0',0);
names = fieldnames(parameters);
for i = 1:numel(names)
    assignin(ws, names{i}, parameters.(names{i}));
end
observation = rlNumericSpec([7 1]);
action = rlNumericSpec([1 1], UpperLimit=1,LowerLimit=-1);
env = rlSimulinkEnv(mdl, [mdl '/RL Agent'], observation, action);
end
