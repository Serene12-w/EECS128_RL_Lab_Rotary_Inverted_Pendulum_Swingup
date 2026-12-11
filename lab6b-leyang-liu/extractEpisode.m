function ep = extractEpisode(experience)
%EXTRACTEPISODE Pull time, angles, actions and reward out of one sim() result.

fn = fieldnames(experience.Observation);
ts = experience.Observation.(fn{1});
obs = squeeze(ts.Data);
if size(obs, 1) ~= 7
    obs = obs.';
end
ep.t     = ts.Time(:);
ep.theta = atan2(obs(1,:), obs(2,:)).';   % arm angle (rad)
ep.phi   = atan2(obs(4,:), obs(5,:)).';   % pendulum angle from upright (rad)

afn = fieldnames(experience.Action);
a = squeeze(experience.Action.(afn{1}).Data);
ep.action = a(:);                          % normalized voltage in [-1, 1]

r = squeeze(experience.Reward.Data);
ep.totalReward = sum(r);
ep.nSteps = numel(r);
end
