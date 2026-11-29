%% Summarize the three 15-case paired evaluations (initial-state seeds 0:2).
repoDir = fileparts(mfilename('fullpath'));
publishedFolder = fullfile(repoDir, 'results', 'lab6b_dampingArm_pm10pct', 'evaluation_extended');
if ~exist('seedFolders', 'var')
    seedFolders = arrayfun(@(s)fullfile(publishedFolder, sprintf('seed%d', s)), ...
        0:2, 'UniformOutput', false);
end
if isvector(seedFolders), seedFolders = reshape(seedFolders, 3, 1); end
assert(size(seedFolders, 1) == 3, 'Provide one row of folders per seed (0:2).');
if ~exist('summaryOutputDir', 'var')
    summaryOutputDir = publishedFolder;
end
if ~isfolder(summaryOutputDir), mkdir(summaryOutputDir); end
allResults = table();
for initialStateSeed = 0:2
    for batch = 1:size(seedFolders, 2)
        t = readtable(fullfile(seedFolders{initialStateSeed+1,batch}, 'evaluation_results.csv'));
        t.initialStateSeed = repmat(initialStateSeed, height(t), 1);
        allResults = [allResults; t]; %#ok<AGROW>
    end
end
if exist('selectedDampingValues', 'var')
    allResults = allResults(ismember(allResults.dampingArm, selectedDampingValues), :);
end
values = unique(allResults.dampingArm)';
if exist('selectedDampingValues', 'var')
    assert(isequal(values(:), sort(unique(selectedDampingValues(:)))), ...
        'A requested damping value is missing from the supplied results.');
end
assert(height(allResults) == numel(values)*15*2, ...
    'Expected 15 starts per agent and damping value.');
writetable(allResults, fullfile(summaryOutputDir, 'combined_results.csv'));

names = {'baseline', 'dampingArm_pm10pct'};
rates = zeros(numel(values), 2);
meanEntry = zeros(numel(values), 2);
rows = cell(numel(values)*2, 5);
for i = 1:numel(values)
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
xticks(values); xticklabels(compose('%.3f', values));
xlabel('Arm damping (N m s/rad)'); ylabel('Success rate (%)');
legend({'Lab 6a baseline','Damping randomized'}, 'Location', 'southwest');
nexttile;
plot(values, meanEntry(:,1), '-o', values, meanEntry(:,2), '-o', 'LineWidth', 1.5);
grid on; xticks(values); xticklabels(compose('%.3f', values));
xlabel('Arm damping (N m s/rad)'); ylabel('Mean sustained entry (s)');
legend({'Lab 6a baseline','Damping randomized'}, 'Location', 'best');
sgtitle('Three seeds; 15 paired initial states per damping');
savefig(fig, fullfile(summaryOutputDir, 'extended_summary.fig'));
exportgraphics(fig, fullfile(summaryOutputDir, 'extended_summary.png'), 'Resolution', 200);
close(fig);
