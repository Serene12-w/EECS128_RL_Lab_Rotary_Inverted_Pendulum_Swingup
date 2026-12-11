function record_lab6b(mode, damping, seed)
%RECORD_LAB6B Export one native Simscape simulation recording.
arguments
    mode (1,1) string {mustBeMember(mode,["fixed","randomized"])} = "randomized"
    damping (1,1) double {mustBePositive} = 0.32
    seed (1,1) double {mustBeNonnegative,mustBeInteger} = 20
end
root = fileparts(mfilename('fullpath'));
out = fullfile(root,'results',mode);
if ~isfolder(out), mkdir(out); end
Simulink.fileGenControl('set','CacheFolder',fullfile(out,'cache'), ...
    'CodeGenFolder',fullfile(out,'codegen'),'createDir',true);
[env,mdl] = lab6b_environment(root);
closeModels = onCleanup(@() lab6b_close(mdl));
env.UseFastRestart = 'off';
saved = load(fullfile(root,'agents',mode+".mat"),'agent');
saved.agent.UseExplorationPolicy = false;
angles = lab6b_test_angles(seed);
env.ResetFcn = @(in) lab6b_reset(in,mdl,angles(1),angles(2),damping);
set_param(mdl,'InternalSimMechanicsExplorerSettings', ...
    fileread(fullfile(root,'models','camera_settings.xml')));
set_param(mdl,'SimMechanicsOpenEditorOnUpdate','on');
sim(saved.agent,env,rlSimulationOptions(MaxSteps=500));
drawnow;
pause(2);
base = tempname;
smwritevideo(mdl,base,VideoFormat='motion jpeg avi', ...
    FrameRate=30,FrameSize=[960 720]);
file = [base '.avi'];
timer = tic;
previousBytes = -1;
stable = 0;
while toc(timer) < 60 && stable < 4
    drawnow;
    pause(0.5);
    entry = dir(file);
    if isempty(entry), continue; end
    if entry.bytes > 1000 && entry.bytes == previousBytes
        stable = stable + 1;
    else
        stable = 0;
    end
    previousBytes = entry.bytes;
end
assert(stable == 4, 'Video export never completed.');
copyfile(file,fullfile(out,sprintf('native_d%.2f_seed%d.avi',damping,seed)),'f');
end
