function in = drResetFcn(in, nominal, range)
%DRRESETFCN Reset function for domain-randomized training.
%   Randomizes the initial state exactly like the Lab 6a reset function,
%   and additionally scales each physical parameter in RANGE by a factor
%   drawn uniformly from RANGE.(name) = [lowFactor highFactor].

in = setVariable(in, "theta0", (2*rand-1)*pi/4);       % arm angle
in = setVariable(in, "phi0", pi + (2*rand-1)*pi/4);    % pendulum near downward
in = setVariable(in, "dtheta0", 0);
in = setVariable(in, "dphi0", 0);

names = fieldnames(range);
for k = 1:numel(names)
    r = range.(names{k});
    factor = r(1) + (r(2) - r(1))*rand;
    in = setVariable(in, names{k}, nominal.(names{k})*factor);
end
end
