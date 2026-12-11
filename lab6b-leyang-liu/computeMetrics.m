function m = computeMetrics(ep, maxSteps)
%COMPUTEMETRICS Swing-up performance metrics for one episode.
%   Success        : episode not terminated by the arm limit AND
%                    |phi| < uprightTol for the whole final 1 s
%   TimeToUpright  : first time |phi| stays below uprightTol for 0.5 s (NaN if never)
%   Terminated     : episode ended early because |theta| > theta_limit
%   Smoothness     : RMS of action change per step (lower = smoother)

uprightTol = 0.2;      % rad (about 11 degrees)
holdTime   = 0.5;      % s
finalWin   = 1.0;      % s

t = ep.t; phi = abs(ep.phi);
dt = median(diff(t));
nHold = max(1, round(holdTime/dt));

m.Terminated = ep.nSteps < maxSteps;
m.Success = ~m.Terminated && all(phi(t >= t(end) - finalWin) < uprightTol);

m.TimeToUpright = NaN;
near = phi < uprightTol;
for k = 1:numel(near) - nHold + 1
    if all(near(k:k + nHold - 1))
        m.TimeToUpright = t(k) - t(1);
        break
    end
end

m.TotalReward = ep.totalReward;
m.Smoothness = sqrt(mean(diff(ep.action).^2));
end
