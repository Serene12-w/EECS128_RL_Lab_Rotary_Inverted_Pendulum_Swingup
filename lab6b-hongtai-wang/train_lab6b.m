function train_lab6b(mode, episodes)
%TRAIN_LAB6B Fine-tune the same Lab 6A checkpoint under two damping schedules.
arguments
    mode (1,1) string {mustBeMember(mode,["fixed","randomized"])}
    episodes (1,1) double {mustBeInteger,mustBePositive} = 60
end
root = fileparts(mfilename('fullpath'));
out = fullfile(root,'results',mode);
if ~isfolder(out), mkdir(out); end
outputFile = fullfile(root,'agents',mode + ".mat");
assert(~isfile(outputFile), 'Move the existing output before retraining: %s', outputFile);
maxNumCompThreads(4);
Simulink.fileGenControl('set','CacheFolder',fullfile(out,'cache'), ...
    'CodeGenFolder',fullfile(out,'codegen'),'createDir',true);
[env, mdl] = lab6b_environment(root);
closeModels = onCleanup(@() lab6b_close(mdl));
env.UseFastRestart = 'on';
saved = load(fullfile(root,'agents','lab6a_default.mat'),'agent');
agent = saved.agent;
agent.UseExplorationPolicy = true;
reset(agent.ExperienceBuffer);
assert(agent.ExperienceBuffer.Length == 0);

initialStream = RandStream('mt19937ar','Seed',609);
dampingStream = RandStream('mt19937ar','Seed',610);
resetHistory = nan(episodes,3);
resetCount = 0;
env.ResetFcn = @randomReset;
options = rlTrainingOptions(MaxEpisodes=episodes, MaxStepsPerEpisode=500, ...
    StopTrainingCriteria="none", Plots="none", Verbose=true, ...
    ScoreAveragingWindowLength=10, SimulationStorageType="none", ...
    SaveAgentCriteria="EpisodeFrequency", SaveAgentValue=15, ...
    SaveAgentDirectory=fullfile(out,'checkpoints'));
rng(608,'twister');
clock = tic;
fprintf('LAB6B_TRAIN_START mode=%s episodes=%d\n',mode,episodes);
trainingStats = train(agent,env,options);
trainingSeconds = toc(clock);
assert(numel(trainingStats.EpisodeIndex) == episodes && resetCount == episodes, ...
    'Unexpected training length or number of resets.');
agent.UseExplorationPolicy = false;
training = table(trainingStats.EpisodeIndex(:),trainingStats.EpisodeReward(:), ...
    trainingStats.EpisodeSteps(:), resetHistory(:,1),resetHistory(:,2),resetHistory(:,3), ...
    'VariableNames',{'Episode','Reward','Steps','Theta0Rad','Phi0Rad','DampingNms'});
writetable(training, fullfile(out,'training.csv'));
settings = struct('mode',mode,'episodes',episodes,'randomSeed',608, ...
    'angleSeed',609,'dampingSeed',610,'sampleTime',0.01,'episodeSeconds',5, ...
    'rewardWeights',[1 1 0.01 0.01 2 20], 'trainingDampingRange',[0.20 0.30], ...
    'fixedDamping',0.25,'trainingSeconds',trainingSeconds);
save(outputFile,'agent','trainingStats','settings','-v7.3');
fprintf('LAB6B_TRAIN_DONE mode=%s episodes=%d seconds=%.2f\n', ...
    mode,episodes,trainingSeconds);

    function in = randomReset(in)
        theta = (2*rand(initialStream)-1)*pi/4;
        phi = pi + (2*rand(initialStream)-1)*pi/4;
        damping = 0.25;
        if mode == "randomized"
            damping = 0.20 + 0.10*rand(dampingStream);
        end
        resetCount = resetCount + 1;
        resetHistory(resetCount,:) = [theta, phi, damping];
        in = lab6b_reset(in,mdl,theta,phi,damping);
    end
end
