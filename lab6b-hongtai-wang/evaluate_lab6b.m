function evaluate_lab6b(mode)
%EVALUATE_LAB6B Test a saved agent on the common damping-by-reset grid.
arguments
    mode (1,1) string {mustBeMember(mode,["fixed","randomized"])}
end
root = fileparts(mfilename('fullpath'));
out = fullfile(root,'results',mode);
if ~isfolder(out), mkdir(out); end
maxNumCompThreads(4);
Simulink.fileGenControl('set','CacheFolder',fullfile(out,'cache'), ...
    'CodeGenFolder',fullfile(out,'codegen'),'createDir',true);
[env,mdl] = lab6b_environment(root);
closeModels = onCleanup(@() lab6b_close(mdl));
env.UseFastRestart = 'on';
saved = load(fullfile(root,'agents',mode+".mat"),'agent');
agent = saved.agent;
agent.UseExplorationPolicy = false;
dampingLevels = [0.15 0.18 0.22 0.25 0.28 0.32 0.35];
seeds = 20:29;
[seedGrid, dampingGrid] = ndgrid(seeds, dampingLevels);
seedColumn = seedGrid(:);
dampingColumn = dampingGrid(:);
n = numel(seedColumn);
initialAngles = zeros(n,2);
for i = 1:n
    initialAngles(i,:) = lab6b_test_angles(seedColumn(i));
end
resetIndex = 0;
env.ResetFcn = @testReset;
options = rlSimulationOptions(MaxSteps=500,NumSimulations=n,SimulationStorageType="none");
fprintf('LAB6B_EVAL_START mode=%s trials=%d\n',mode,n);
episodes = sim(agent,env,options);
assert(numel(episodes) == n && resetIndex == n);

rows = cell(n,1);
traces = cell(n,1);
for i = 1:n
    obsNames = fieldnames(episodes(i).Observation);
    obs = episodes(i).Observation.(obsNames{1});
    t = double(obs.Time(:));
    values = squeeze(double(obs.Data));
    if size(values,1) == 7, values = values.'; end
    assert(size(values,2) == 7 && all(isfinite(values),'all'));
    theta = atan2(values(:,1),values(:,2));
    phi = atan2(values(:,4),values(:,5));
    dtheta = values(:,3);
    dphi = values(:,6);
    actionNames = fieldnames(episodes(i).Action);
    action = episodes(i).Action.(actionNames{1});
    aTime = double(action.Time(:));
    aData = double(action.Data(:));
    if numel(aTime) > 1
        voltage = 6*interp1(aTime,aData,t,'previous','extrap');
    else
        voltage = repmat(6*aData(1),size(t));
    end
    assert(all(abs(voltage)<=6+1e-9));
    upright = abs(phi) <= deg2rad(15) & abs(dphi) <= 2;
    edges = diff([false; upright; false]);
    starts = find(edges == 1);
    ends = find(edges == -1)-1;
    durations = t(ends)-t(starts);
    sustained = find(durations >= 0.5-1e-9,1);
    longest = max([0;durations]);
    firstSustained = NaN;
    if ~isempty(sustained), firstSustained = t(starts(sustained)); end
    complete = t(end) >= 4.99-1e-9;
    lastHalfSecond = t >= 4.5-1e-9;
    finalBalance = complete && all(upright(lastHalfSecond));
    rows{i} = table(mode,dampingColumn(i),seedColumn(i),initialAngles(i,1), ...
        initialAngles(i,2),t(end),~isempty(sustained),finalBalance, ...
        firstSustained,longest,mean(upright),max(abs(theta)),sqrt(mean(voltage.^2)), ...
        'VariableNames',{'Mode','DampingNms','Seed','Theta0Rad','Phi0Rad', ...
        'DurationS','SwingUp','FinalBalance','FirstSustainedUprightS', ...
        'LongestUprightS','UprightSampleFraction','MaxAbsArmRad','RmsVoltageV'});
    traces{i} = table(repmat(dampingColumn(i),size(t)),repmat(seedColumn(i),size(t)), ...
        t,theta,phi,dtheta,dphi,voltage,'VariableNames',{'DampingNms','Seed', ...
        'TimeS','ThetaRad','PhiRad','ThetaRateRadS','PhiRateRadS','VoltageV'});
end
writetable(vertcat(rows{:}),fullfile(out,'evaluation.csv'));
writetable(vertcat(traces{:}),fullfile(out,'trajectories.csv'));
fprintf('LAB6B_EVAL_DONE mode=%s trials=%d\n',mode,n);

    function in = testReset(in)
        resetIndex = resetIndex + 1;
        in = lab6b_reset(in,mdl,initialAngles(resetIndex,1), ...
            initialAngles(resetIndex,2),dampingColumn(resetIndex));
    end
end
