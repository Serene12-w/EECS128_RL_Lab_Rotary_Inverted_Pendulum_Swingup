function in = fixedResetFcn(in, ic, params)
%FIXEDRESETFCN Reset function for evaluation: fixed initial state and parameters.
%   ic     = [theta0, phi0] (rad), zero initial velocities
%   params = struct with fields motorResistance, dampingArm, dampingPendulum

in = setVariable(in, "theta0", ic(1));
in = setVariable(in, "phi0", ic(2));
in = setVariable(in, "dtheta0", 0);
in = setVariable(in, "dphi0", 0);

names = fieldnames(params);
for k = 1:numel(names)
    in = setVariable(in, names{k}, params.(names{k}));
end
end
