%% Summarize the three 15-case paired evaluations (initial-state seeds 0:2).
repoDir = fileparts(mfilename('fullpath'));
publishedFolder = fullfile(repoDir, 'results', 'lab6b_dampingArm_pm10pct', 'evaluation_extended');
if ~exist('seedFolders', 'var')
    seedFolders = arrayfun(@(s)fullfile(publishedFolder, sprintf('seed%d', s)), ...
        0:2, 'UniformOutput', false);
end
if ~exist('summaryOutputDir', 'var')
    summaryOutputDir = publishedFolder;
end
if ~isfolder(summaryOutputDir), mkdir(summaryOutputDir); end
allResults = table();
for initialStateSeed = 0:2
    t = readtable(fullfile(seedFolders{initialStateSeed+1}, 'evaluation_results.csv'));
    t.initialStateSeed = repmat(initialStateSeed, height(t), 1);
    allResults = [allResults; t]; %#ok<AGROW>
end
assert(height(allResults) == 90, 'Expected 45 paired cases (90 agent results).');
writetable(allResults, fullfile(summaryOutputDir, 'combined_results.csv'));

values = [0.20 0.25 0.30];
names = {'baseline', 'dampingArm_pm10pct'};
rates = zeros(3, 2);
meanEntry = zeros(3, 2);
rows = cell(6, 5);
for i = 1:3
    for j = 1:2
        selected = allResults.dampingArm == values(i) & strcmp(allResults.agent, names{j});
        assert(nnz(selected) == 15, 'Expected 15 starts per agent and damping value.');
        nSuccess = sum(allResults.success(selected));
        rates(i,j) = 100*nSuccess/15;
        meanEntry(i,j) = mean(allResults.sustainedEntry_s(selected));
        rows((i-1)*2+j,:) = {values(i), names{j}, nSuccess, 15, meanEntry(i,j)};
    end
end
summary = cell2table(rows, 'VariableNames', ...
    {'dampingArm','agent','successes','trials','meanSustainedEntry_s'});
writetable(summary, fullfile(summaryOutputDir, 'summary_by_damping.csv'));

fig = figure('Visible', 'off', 'Position', [100 100 1100 450]);
tiledlayout(1, 2, 'Padding', 'compact');
nexttile;
bar(values, rates, 'grouped'); ylim([0 105]); grid on;
xticks(values); xticklabels(compose('%.2f', values));
xlabel('Arm damping (N m s/rad)'); ylabel('Success rate (%)');
legend({'Lab 6a baseline','Damping randomized'}, 'Location', 'southwest');
nexttile;
plot(values, meanEntry(:,1), '-o', values, meanEntry(:,2), '-o', 'LineWidth', 1.5);
grid on; xticks(values); xticklabels(compose('%.2f', values));
xlabel('Arm damping (N m s/rad)'); ylabel('Mean sustained entry (s)');
legend({'Lab 6a baseline','Damping randomized'}, 'Location', 'best');
sgtitle('Three seeds; 15 paired initial states per damping');
savefig(fig, fullfile(summaryOutputDir, 'extended_summary.fig'));
exportgraphics(fig, fullfile(summaryOutputDir, 'extended_summary.png'), 'Resolution', 200);
close(fig);
