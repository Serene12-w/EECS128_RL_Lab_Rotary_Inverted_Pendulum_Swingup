% Compare the saved 10-episode moving-average reward curves.
repoDir = fileparts(mfilename('fullpath'));
paths = {fullfile(repoDir,'results','lab6b_dampingArm_pm10pct','training_stats.mat'), ...
    fullfile(repoDir,'results','lab6b_motorResistance_pm10pct','training_stats.mat'), ...
    fullfile(repoDir,'results','lab6b_joint_pm10pct','training_stats.mat')};
labels = {'Arm damping','Motor resistance','Both parameters'};
styles = {'-','--',':'};
outputDir = fullfile(repoDir,'results','lab6b_four_agent_factorial');
if ~isfolder(outputDir), mkdir(outputDir); end
fig = figure('Visible','off');
hold on;
for k = 1:3
    data = load(paths{k},'trainingStats');
    stats = data.trainingStats;
    plot(stats.EpisodeIndex,stats.AverageReward,styles{k},'LineWidth',1.4);
end
xlabel('Episode'); ylabel('10-episode moving-average reward');
title('SAC training under three domain-randomization designs');
legend(labels,'Location','best'); grid on;
savefig(fig,fullfile(outputDir,'training_comparison.fig'));
exportgraphics(fig,fullfile(outputDir,'training_comparison.png'),'Resolution',300);
close(fig);
