function [p,x,labels] = p3_config(root,mode,J,w,ramp,C,P,I,T)
% Explicit shared limits. I is instantaneous alpha-beta amplitude.
[p,x,labels]=dc_config(fullfile(root,'parameters.mat'),mode,J,w,ramp,C,P,0);
% Current, torque, command headroom, soft setpoint, hold hysteresis or
% continuous feedback width, actuator delay ticks, pulse budget, time constant.
p(26:33)=[I,T,0.85,760,25,0,900,30];
p(34)=1.2; % Command headroom below the shared electromagnetic torque ceiling.
x(25:55)=0;
labels=[labels,"i_within_step_A","abs_torque_within_step_Nm", ...
    "pulse_heat_J","constraint_code","flux_within_step_Wb"];
end
