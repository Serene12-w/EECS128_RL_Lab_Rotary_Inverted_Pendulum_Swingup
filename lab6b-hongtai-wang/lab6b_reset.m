function in = lab6b_reset(in, mdl, theta, phi, damping)
%LAB6B_RESET Apply a recorded initial condition and damping to one episode.
in = in.setVariable('theta0', theta, Workspace=mdl);
in = in.setVariable('phi0', phi, Workspace=mdl);
in = in.setVariable('dampingArm', damping, Workspace=mdl);
end
