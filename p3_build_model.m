function file = p3_build_model(root)
% Build a portable Simulink model from the versioned two-stage solver.
name='SIMOTICS_Regenerative_Braking';
file=fullfile(root,[name '.slx']);
if bdIsLoaded(name), close_system(name,0); end
new_system(name);
set_param(name,'Solver','FixedStepDiscrete','FixedStep','5e-5',...
    'StopTime','3.5','ReturnWorkspaceOutputs','on',...
    'PostLoadFcn',"addpath(fileparts(get_param(bdroot,'FileName')));");
robustFile=fullfile(root,'results','robust_recommended.csv');
if isfile(robustFile)
    choice=readtable(robustFile);
else
    choice=readtable(fullfile(root,'results','recommended.csv'));
end
[params,state] = p3_config(root,choice.mode,choice.J,choice.w0,choice.ramp_s, ...
    choice.C_F,choice.brake_limit_W,choice.I_limit,choice.T_limit);
params([29 30])=[choice.soft_V,choice.width_or_horizon];
if ismember("torque_guard_Nm",choice.Properties.VariableNames)
    params(34)=choice.torque_guard_Nm;
end
mw=get_param(name,'ModelWorkspace');
assignin(mw,'params',params);
assignin(mw,'initial_state',state);
add_block('simulink/Sources/Constant',[name '/Motor and bus parameters'],...
    'Value','params','Position',[35 60 175 100]);
add_block('simulink/Discrete/Unit Delay',[name '/Motor and DC energy state'],...
    'InitialCondition','initial_state','SampleTime','5e-5','Position',[75 178 140 235]);
add_block('simulink/User-Defined Functions/MATLAB Function',[name '/FOC and brake supervisor'],...
    'Position',[245 89 435 234]);
chart=sfroot;
c=chart.find('-isa','Stateflow.EMChart','Path',[name '/FOC and brake supervisor']);
c.Script=sprintf(['function [u,d,next,reserve,request]=controller(x,p)\n' ...
    '[u,d,next,reserve,request]=p3_controller(x,p);\nend\n']);
add_block('simulink/User-Defined Functions/MATLAB Function',[name '/SVPWM bridge ACIM and DC link'],...
    'Position',[540 90 765 245]);
c=chart.find('-isa','Stateflow.EMChart','Path',[name '/SVPWM bridge ACIM and DC link']);
c.Script=sprintf(['function [next,y,trip,scope]=powerStage(x,p,u,d,reserve,request)\n' ...
    '[next,y]=p3_switching(x,p,u,d,reserve,request);\ntrip=y(10);\n' ...
    'scope=[y(1),y(2),y(3),y(4),y(5),y(7)];\nend\n']);
add_block('simulink/Sinks/To Workspace',[name '/Engineering trace'],...
    'VariableName','drive_trace','SaveFormat','Timeseries','Position',[830 125 967 154]);
add_block('simulink/Sinks/Stop Simulation',[name '/Hard constraint trip'],...
    'Position',[830 174 970 210]);
add_block('simulink/Sinks/Scope',[name '/Speed Bus Power and Torque'],...
    'Position',[850 247 902 287]);
ln(name,'Motor and bus parameters/1','FOC and brake supervisor/2');
ln(name,'Motor and bus parameters/1','SVPWM bridge ACIM and DC link/2');
ln(name,'Motor and DC energy state/1','FOC and brake supervisor/1');
ln(name,'FOC and brake supervisor/3','SVPWM bridge ACIM and DC link/1');
ln(name,'FOC and brake supervisor/1','SVPWM bridge ACIM and DC link/3');
ln(name,'FOC and brake supervisor/2','SVPWM bridge ACIM and DC link/4');
ln(name,'FOC and brake supervisor/4','SVPWM bridge ACIM and DC link/5');
ln(name,'FOC and brake supervisor/5','SVPWM bridge ACIM and DC link/6');
ln(name,'SVPWM bridge ACIM and DC link/1','Motor and DC energy state/1');
ln(name,'SVPWM bridge ACIM and DC link/2','Engineering trace/1');
ln(name,'SVPWM bridge ACIM and DC link/3','Hard constraint trip/1');
ln(name,'SVPWM bridge ACIM and DC link/4','Speed Bus Power and Torque/1');
note=Simulink.Annotation(name,sprintf(['SIMOTICS 1LE1001-1AB42-2AA4 parameters / flux-command FOC / two-level SVPWM\n' ...
    'One-way source + capacitor + regulated brake chopper + pulse thermal proxy\n' ...
    'Hard monitors: switching-period Vdc, current, electromagnetic torque and heat\n' ...
    '2: fixed ramp | 3: halt/resume | 4: simple power budget | 5: continuous ramp | 6: loss-aware torque cap']));
note.Position=[350 325];
save_system(name,file);
end

function ln(model,source,dest)
add_line(model,source,dest,'autorouting','on');
end
