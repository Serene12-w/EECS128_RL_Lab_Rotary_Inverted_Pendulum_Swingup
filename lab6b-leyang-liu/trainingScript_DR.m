%% Lab 6b: SAC training WITH domain randomization
% Identical to the Lab 6a baseline (Run 1, default parameters) except that
% every training episode uses randomly scaled physical parameters.
% Output: experiment_DR.mat, policy_DR.mat, training_curve_DR.png,
%         simulation_DR.mp4
% Run checkDomainRandomization.m once before this script (about 1 minute).

dr_common_setup   % constants, model, environment (q6 = 20, as in Run 1)

%% ========================================================================
%  DOMAIN RANDOMIZATION (the only change from the baseline)
%  ========================================================================
% Multiplicative factors applied to the nominal values, sampled uniformly
% at the start of every episode.
drRange.motorResistance = [0.7 1.3];   % +-30%
drRange.dampingArm      = [0.5 1.5];   % +-50%
drRange.dampingPendulum = [0.5 1.5];   % +-50%

env.ResetFcn = @(in) drResetFcn(in, nominal, drRange);

%% ========================================================================
%  SAC HYPERPARAMETERS (same as baseline)
%  ========================================================================
useParallelTraining = false;
networkHiddenUnits = 256;
experienceBufferLength = 1e6;
miniBatchSize = 256;
numEpoch = 3;
actorLearnRate = 5e-4;
criticLearnRate = 3e-4;
targetSmoothFactor = 0.005;
targetEntropy = -1;
entropyLearnRate = 3e-4;

maxEpisodes = 500;
scoreAveragingWindow = 10;
evaluationFrequency = 100;
numEvaluationEpisodes = 3;

previousRngState = rng(0, "twister");

%% Agent
initOpts = rlAgentInitializationOptions(NumHiddenUnit=networkHiddenUnits);
agentOpts = rlSACAgentOptions( ...
    SampleTime=Ts, ...
    ExperienceBufferLength=experienceBufferLength, ...
    MiniBatchSize=miniBatchSize, ...
    NumEpoch=numEpoch, ...
    TargetSmoothFactor=targetSmoothFactor);
agentOpts.ActorOptimizerOptions.Algorithm = "adam";
agentOpts.ActorOptimizerOptions.LearnRate = actorLearnRate;
agentOpts.ActorOptimizerOptions.GradientThreshold = 1;
for i = 1:2
    agentOpts.CriticOptimizerOptions(i).Algorithm = "adam";
    agentOpts.CriticOptimizerOptions(i).LearnRate = criticLearnRate;
    agentOpts.CriticOptimizerOptions(i).GradientThreshold = 1;
end
agentOpts.EntropyWeightOptions.TargetEntropy = targetEntropy;
agentOpts.EntropyWeightOptions.LearnRate = entropyLearnRate;

rng(0, "twister");
agent = rlSACAgent(obsInfo, actInfo, initOpts, agentOpts);

%% Training
trainOpts = rlTrainingOptions( ...
    MaxEpisodes=maxEpisodes, ...
    MaxStepsPerEpisode=maxSteps, ...
    ScoreAveragingWindowLength=scoreAveragingWindow, ...
    StopTrainingCriteria="none");
trainOpts.UseParallel = useParallelTraining;
if useParallelTraining
    trainOpts.ParallelizationOptions.Mode = "async";
end
evl = rlEvaluator(EvaluationFrequency=evaluationFrequency, NumEpisodes=numEvaluationEpisodes);

set_param(mdl, 'SimMechanicsOpenEditorOnUpdate', 'off');
fprintf('Starting domain-randomized training with %d episodes...\n', maxEpisodes);
rng(0, "twister");
trainingStats = train(agent, env, trainOpts, Evaluator=evl);

%% Save agent, statistics and hardware policy
save("experiment_DR.mat", "agent", "trainingStats", "drRange", "nominal");
generatePolicyBlock(agent, MATFileName="policy_DR.mat");

%% Training curve
figure
plot(trainingStats.EpisodeIndex, trainingStats.EpisodeReward, Color=[0.6 0.6 0.6]); hold on
plot(trainingStats.EpisodeIndex, trainingStats.AverageReward, "k--", LineWidth=2);
grid on
xlabel("Training episode"); ylabel("Episode reward")
legend("Episode reward", "Average reward", Location="southeast")
title("Domain-randomized SAC training")
exportgraphics(gcf, "training_curve_DR.png", Resolution=300)

%% Simulation video at nominal parameters
set_param(mdl, 'SimMechanicsOpenEditorOnUpdate', 'on');
env.ResetFcn = @(in) fixedResetFcn(in, [0, pi], nominal);
rng(0, "twister");
experience = sim(agent, env, rlSimulationOptions(MaxSteps=maxSteps));
smwritevideo(mdl, "simulation_DR", VideoFormat="mpeg-4");

rng(previousRngState);
fprintf('Done. Saved experiment_DR.mat, policy_DR.mat, training_curve_DR.png, simulation_DR.mp4\n');
