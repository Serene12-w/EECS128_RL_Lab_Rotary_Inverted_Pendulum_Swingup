%% Lab 6b: robustness evaluation, baseline (Lab 6a Run 1) vs domain-randomized agent
% Runs both agents from the same N initial states under several physical
% parameter conditions (some inside the training range, some outside),
% then reports success rate, time to upright, termination and smoothness.
% Output: robustness_results.mat, robustness_results.csv,
%         robustness_summary.csv, robustness_success_rate.png,
%         robustness_time_to_upright.png
% Typical run time: a few minutes.

dr_common_setup
set_param(mdl, 'SimMechanicsOpenEditorOnUpdate', 'off');

S1 = load("experiment_1.mat");   agents.Baseline = S1.agent;
S2 = load("experiment_DR.mat");  agents.DR       = S2.agent;
agentNames = string(fieldnames(agents));

% --- Test conditions: factors on [motorResistance, dampingArm, dampingPendulum] ---
% "inTraining" = whether the condition lies inside the DR training range
conditions = {
    "Nominal",                    1.0, 1.0, 1.0, true
    "R x0.7",                     0.7, 1.0, 1.0, true
    "R x1.3",                     1.3, 1.0, 1.0, true
    "R x0.5 (unseen)",            0.5, 1.0, 1.0, false
    "R x1.6 (unseen)",            1.6, 1.0, 1.0, false
    "Arm damping x2 (unseen)",    1.0, 2.0, 1.0, false
    "Pend. damping x3 (unseen)",  1.0, 1.0, 3.0, false
    "Combined x1.3/x1.5/x1.5",    1.3, 1.5, 1.5, true
    };
condNames = string(conditions(:,1));

% --- Same random initial states for every agent and condition ---
N = 10;
rng(1, "twister");
ICs = [(2*rand(N,1) - 1)*pi/4, pi + (2*rand(N,1) - 1)*pi/4];

simOpts = rlSimulationOptions(MaxSteps=maxSteps);
rows = {};
for c = 1:size(conditions, 1)
    p = nominal;
    p.motorResistance = conditions{c,2}*nominal.motorResistance;
    p.dampingArm      = conditions{c,3}*nominal.dampingArm;
    p.dampingPendulum = conditions{c,4}*nominal.dampingPendulum;
    for a = 1:numel(agentNames)
        for i = 1:N
            env.ResetFcn = @(in) fixedResetFcn(in, ICs(i,:), p);
            ep = extractEpisode(sim(agents.(agentNames(a)), env, simOpts));
            m = computeMetrics(ep, maxSteps);
            rows(end+1, :) = {agentNames(a), condNames(c), conditions{c,5}, i, ...
                m.Success, m.TimeToUpright, m.Terminated, m.TotalReward, m.Smoothness}; %#ok<SAGROW>
        end
        fprintf('%-28s %-9s done\n', condNames(c), agentNames(a));
    end
end

results = cell2table(rows, VariableNames=["Agent","Condition","InTraining","Run", ...
    "Success","TimeToUpright","Terminated","TotalReward","Smoothness"]);
results.Condition = categorical(string(results.Condition), condNames);
results.Agent = categorical(string(results.Agent));

%% Summary table (one row per condition and agent)
succ = zeros(numel(condNames), numel(agentNames));
ttu  = NaN(numel(condNames), numel(agentNames));
sRows = {};
for c = 1:numel(condNames)
    for a = 1:numel(agentNames)
        sel = results.Condition == condNames(c) & results.Agent == agentNames(a);
        succ(c,a) = 100*mean(results.Success(sel));
        ttu(c,a)  = mean(results.TimeToUpright(sel & results.Success), "omitnan");
        sRows(end+1, :) = {condNames(c), agentNames(a), conditions{c,5}, succ(c,a), ...
            100*mean(results.Terminated(sel)), ttu(c,a), ...
            mean(results.TotalReward(sel)), mean(results.Smoothness(sel))}; %#ok<SAGROW>
    end
end
summary = cell2table(sRows, VariableNames=["Condition","Agent","InTraining", ...
    "SuccessRatePct","TerminatedPct","MeanTimeToUpright_s","MeanTotalReward","MeanSmoothness"]);
disp(summary)

save("robustness_results.mat", "results", "summary", "conditions", "ICs");
writetable(results, "robustness_results.csv");
writetable(summary, "robustness_summary.csv");

%% Plots
x = categorical(condNames, condNames);

figure(Position=[100 100 900 420])
bar(x, succ); grid on
ylabel("Swing-up success rate (%)"); ylim([0 105])
legend("Baseline (Lab 6a Run 1)", "Domain randomized", Location="southoutside", Orientation="horizontal")
title(sprintf("Swing-up success across model variations (N = %d initial states each)", N))
exportgraphics(gcf, "robustness_success_rate.png", Resolution=300)

figure(Position=[100 100 900 420])
bar(x, ttu); grid on
ylabel("Mean time to upright (s), successful runs")
legend("Baseline (Lab 6a Run 1)", "Domain randomized", Location="southoutside", Orientation="horizontal")
title("Time to reach upright across model variations")
exportgraphics(gcf, "robustness_time_to_upright.png", Resolution=300)
