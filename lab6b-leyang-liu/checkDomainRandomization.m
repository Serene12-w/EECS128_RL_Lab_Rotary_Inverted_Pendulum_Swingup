%% Quick check (about 1 minute): do parameter changes actually reach the simulation?
% Simulates the Lab 6a baseline agent twice from the same initial state,
% once with nominal parameters and once with doubled resistance/damping.
% If the two trajectories are identical, the randomization would silently
% do nothing, so do not start the long training run.

dr_common_setup

S = load("experiment_1.mat");          % Lab 6a baseline (Run 1)
baseAgent = S.agent;
simOpts = rlSimulationOptions(MaxSteps=maxSteps);
ic = [0, pi - 0.3];

pNom = nominal;
pBig = nominal;
pBig.motorResistance = 2*nominal.motorResistance;
pBig.dampingArm      = 2*nominal.dampingArm;
pBig.dampingPendulum = 2*nominal.dampingPendulum;

env.ResetFcn = @(in) fixedResetFcn(in, ic, pNom);
e1 = extractEpisode(sim(baseAgent, env, simOpts));
env.ResetFcn = @(in) fixedResetFcn(in, ic, pBig);
e2 = extractEpisode(sim(baseAgent, env, simOpts));

n = min(numel(e1.phi), numel(e2.phi));
d = max(abs(e1.phi(1:n) - e2.phi(1:n)));
figure
plot(e1.t, e1.phi, e2.t, e2.phi, LineWidth=1.2); grid on
xlabel("Time (s)"); ylabel("\phi (rad)")
legend("Nominal parameters", "2x resistance and damping")
title("Check: parameter changes reach the simulation")

if d > 1e-3
    fprintf('OK: trajectories differ (max |dphi| = %.3f rad). Randomization works; run trainingScript_DR.\n', d);
else
    error('Trajectories are identical: parameter changes are NOT taking effect. Do not train yet.');
end
