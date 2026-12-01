%% Paired 3-by-3 motor-resistance and arm-damping sweep for four policies.
% Each cell uses five starts from each of seeds 0, 1, and 2.
repoDir = fileparts(mfilename('fullpath'));
oldDir = fullfile(repoDir, 'results', 'lab6b_dampingArm_pm10pct', 'agents');
motorFile = fullfile(repoDir, 'results', 'lab6b_motorResistance_pm10pct', 'Agent500.mat');
jointFile = fullfile(repoDir, 'results', 'lab6b_joint_pm10pct', 'Agent500.mat');
outputDir = fullfile(repoDir, 'runs', ...
    [char(datetime('now', 'Format', 'yyyyMMdd_HHmmss')) '_four_agent_evaluation']);
assert(isfile(motorFile) && isfile(jointFile), 'New final agents are missing.');
mkdir(outputDir);

% Match the published training setup.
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
load_system(mdl);
set_param(mdl, 'SimulationMode', 'accelerator', 'FastRestart', 'on', ...
    'SimMechanicsOpenEditorOnUpdate', 'off');
env = rlSimulinkEnv(mdl, [mdl '/RL Agent'], rlNumericSpec([7 1]), ...
    rlNumericSpec([1 1], UpperLimit=1, LowerLimit=-1));
simOpts = rlSimulationOptions(MaxSteps=round(5/Ts));

b = load(fullfile(oldDir, 'baseline_experiment_1.mat'), 'agent');
d = load(fullfile(oldDir, 'Agent500.mat'), 'saved_agent');
m = load(motorFile, 'saved_agent');
j = load(jointFile, 'saved_agent');
agents = {b.agent, d.saved_agent, m.saved_agent, j.saved_agent};
names = {'baseline', 'damping_only', 'motor_only', 'joint'};
for k = 1:4, agents{k}.UseExplorationPolicy = false; end

dampingValues = [0.20 0.25 0.30];
motorValues = [0.176 0.22 0.264];
tol = deg2rad(15);
rows = cell(numel(dampingValues)*numel(motorValues)*15*4, 11);
row = 0;
for seed = 0:2
    rng(seed, 'twister');
    thetaStarts = (2*rand(1,5)-1)*pi/4;
    phiStarts = pi + (2*rand(1,5)-1)*pi/4;
    for a = dampingValues
        for r = motorValues
            for trial = 1:5
                for k = 1:4
                    env.ResetFcn = @(in) resetCase(in, thetaStarts(trial), ...
                        phiStarts(trial), a, r);
                    exp = sim(agents{k}, env, simOpts);
                    obs = exp.Observation.obs1;
                    t = obs.Time(:);
                    phi = atan2(squeeze(obs.Data(4,1,:)), ...
                        squeeze(obs.Data(5,1,:)));
                    outside = find(abs(phi) > tol, 1, 'last');
                    if isempty(outside), entry = t(1);
                    elseif outside == numel(t), entry = NaN;
                    else, entry = t(outside+1);
                    end
                    success = t(end) >= 5-Ts && ~isnan(entry) && entry <= 2;
                    row = row+1;
                    rows(row,:) = {names{k},a,r,seed,trial,thetaStarts(trial), ...
                        phiStarts(trial),success,entry,t(end),rad2deg(phi(end))};
                    trace = table(t, rad2deg(phi), ...
                        'VariableNames', {'time_s','pendulum_angle_deg'});
                    writetable(trace, fullfile(outputDir, sprintf( ...
                        'angle_%s_d%.3f_r%.3f_seed%d_trial%d.csv', ...
                        names{k},a,r,seed,trial)));
                    if mod(row,20)==0
                        fprintf('Completed %d/%d simulations\n', row, size(rows,1));
                    end
                end
            end
        end
    end
end
results = cell2table(rows, 'VariableNames', {'agent','dampingArm', ...
    'motorResistance','seed','trial','theta0','phi0','success', ...
    'sustainedEntry_s','simulationEnd_s','finalAngle_deg'});
writetable(results, fullfile(outputDir, 'evaluation_results.csv'));
save(fullfile(outputDir, 'evaluation_results.mat'), 'results', ...
    'dampingValues', 'motorValues', 'tol');

summaryRows = cell(9*4,5);
summaryIndex = 0;
for k = 1:4
    for a = dampingValues
        for r = motorValues
            pick = strcmp(results.agent,names{k}) & ...
                results.dampingArm==a & results.motorResistance==r;
            summaryIndex = summaryIndex+1;
            summaryRows(summaryIndex,:) = {names{k},a,r, ...
                sum(results.success(pick)), ...
                mean(results.sustainedEntry_s(pick),'omitnan')};
        end
    end
end
summary = cell2table(summaryRows, 'VariableNames', ...
    {'agent','dampingArm','motorResistance','successesOf15','meanEntry_s'});
writetable(summary, fullfile(outputDir, 'summary_by_condition.csv'));
agentSummary = groupsummary(results, 'agent', {'sum','mean'}, 'success');
writetable(agentSummary, fullfile(outputDir, 'summary_by_agent.csv'));

fig = figure('Visible','off','Position',[100 100 1450 650]);
tiledlayout(2,4,'TileSpacing','compact');
for k = 1:4
    pick = strcmp(summary.agent,names{k});
    s = summary(pick,:);
    successGrid = reshape(s.successesOf15,3,3)';
    timeGrid = reshape(s.meanEntry_s,3,3)';
    nexttile(k); imagesc(successGrid,[0 15]); colorbar;
    title([names{k} ' success / 15']);
    xticks(1:3); xticklabels(compose('%.3f',motorValues));
    yticks(1:3); yticklabels(compose('%.3f',dampingValues));
    xlabel('Motor resistance (Ohm)'); ylabel('Arm damping (N m s/rad)');
    nexttile(k+4); imagesc(timeGrid,[0 2.5]); colorbar;
    title([names{k} ' mean entry (s)']);
    xticks(1:3); xticklabels(compose('%.3f',motorValues));
    yticks(1:3); yticklabels(compose('%.3f',dampingValues));
    xlabel('Motor resistance (Ohm)'); ylabel('Arm damping (N m s/rad)');
end
sgtitle('5 s swing-up: 15 matched starts per parameter pair');
savefig(fig, fullfile(outputDir, 'factorial_summary.fig'));
exportgraphics(fig, fullfile(outputDir, 'factorial_summary.png'), 'Resolution',200);
close(fig);
set_param(mdl, 'FastRestart', 'off');
close_system(mdl, 0);
close_system('QuanserQube', 0);
fprintf('Evaluation complete: %s\n', outputDir);

function in = resetCase(in, theta, phi, damping, resistance)
in = setVariable(in, 'theta0', theta);
in = setVariable(in, 'phi0', phi);
in = setVariable(in, 'dtheta0', 0);
in = setVariable(in, 'dphi0', 0);
in = setVariable(in, 'dampingArm', damping);
in = setVariable(in, 'motorResistance', resistance);
end
