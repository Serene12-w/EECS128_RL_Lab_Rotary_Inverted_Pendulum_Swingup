function makePhysicalParamsRuntime(mdl)
%MAKEPHYSICALPARAMSRUNTIME Allow the physical parameters to change between episodes.
%   In QuanserQube.slx the motor resistance and the two joint dampings are
%   "compile-time" Simscape parameters, which cannot change while Fast
%   Restart is on. This switches them to "run-time" so the reset function
%   can set new values every episode. With unchanged values the simulation
%   behaves exactly as before.
%
%   Changes are made in memory only. If MATLAB asks to save rotpen_rl when
%   you close it, choose "Don't save" to keep the original Lab 6a model.

blk = mdl + "/Qube servo1";
set_param(mdl, 'FastRestart', 'off');   % must be off while editing

% Break the library link of this one instance so its inner blocks can be edited
if ~strcmp(get_param(blk, 'LinkStatus'), 'inactive')
    set_param(blk, 'LinkStatus', 'inactive');
end

set_param(blk + "/DC Motor model/DC Motor", 'Ra_conf', 'runtime');                          % motorResistance
set_param(blk + "/Pendulum Physical Model/Revolute Joint", 'DampingCoefficient_conf', 'runtime');  % dampingArm
set_param(blk + "/Pendulum Physical Model/Revolute Joint2", 'DampingCoefficient_conf', 'runtime'); % dampingPendulum

% With a run-time Ra, Simscape can no longer simplify the motor circuit and
% asks for the time derivative of the voltage input. The agent's voltage is
% piecewise constant (held for each 0.01 s step), so its derivative is
% exactly zero: tell the input converters so. This does not change the
% simulated behavior.
convs = find_system(char(blk + "/DC Motor model"), 'LookUnderMasks', 'all', ...
    'FollowLinks', 'on', 'ReferenceBlock', 'nesl_utility/Simulink-PS Converter');
if isempty(convs)   % fallback: match by block name
    convs = find_system(char(blk + "/DC Motor model"), 'LookUnderMasks', 'all', ...
        'FollowLinks', 'on', 'Regexp', 'on', 'Name', '^Simulink-PS Converter');
end
for k = 1:numel(convs)
    set_param(convs{k}, 'FilteringAndDerivatives', 'zero');
end
end
