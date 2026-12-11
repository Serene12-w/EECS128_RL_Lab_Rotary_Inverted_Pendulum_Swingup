function verify_lab6b_damping
%VERIFY_LAB6B_DAMPING Verify that damping changes reach the compiled plant.
root = fileparts(mfilename('fullpath'));
[env,mdl] = lab6b_environment(root);
closeModels = onCleanup(@() lab6b_close(mdl));
checkpoint = load(fullfile(root,'agents','lab6a_default.mat'),'agent');
checkpoint.agent.UseExplorationPolicy = false;
angles = [0.2, 3.3];
dampings = [0.15 0.35 0.15];
index = 0;
env.UseFastRestart = 'on';
env.ResetFcn = @nextReset;
opts = rlSimulationOptions(MaxSteps=175,NumSimulations=3);
batch = sim(checkpoint.agent,env,opts);
assert(index == 3 && numel(batch) == 3);
env.UseFastRestart = 'off';
set_param(mdl,'FastRestart','off');
env.ResetFcn = @(in) lab6b_reset(in,mdl,angles(1),angles(2),0.35);
fresh = sim(checkpoint.agent,env,rlSimulationOptions(MaxSteps=175));
[separation, repeatError, referenceError] = deal( ...
    difference(batch(1),batch(2)),difference(batch(1),batch(3)), ...
    difference(batch(2),fresh));
assert(separation > 1e-2 && repeatError < 1e-7 && referenceError < 1e-4);
report = table(separation,repeatError,referenceError);
writetable(report,fullfile(root,'results','damping_verification.csv'));
disp(report);

    function in = nextReset(in)
        index = index + 1;
        in = lab6b_reset(in,mdl,angles(1),angles(2),dampings(index));
    end
end

function error = difference(a,b)
names = fieldnames(a.Observation);
x = squeeze(double(a.Observation.(names{1}).Data));
y = squeeze(double(b.Observation.(names{1}).Data));
if size(x,1) ~= 7, x = x.'; end
if size(y,1) ~= 7, y = y.'; end
n = min(size(x,2),size(y,2));
error = max(abs(x(:,1:n)-y(:,1:n)),[],'all');
end
