function [r,trace] = p3_run(p,x,labels,duration)
% Same switching-rate functions as the graphical model. Keep only a short
% record to find the first 50-ms contiguous hold inside the stop band.
Ts=p(7); initial=x;
data=zeros(round(duration/Ts),numel(labels));
hold=0;
for j=1:size(data,1)
    [u,d,x,reserve,request]=p3_controller(x,p);
    [x,y]=p3_switching(x,p,u,d,reserve,request);
    data(j,:)=y.';
    if j*Ts>=p(21) && abs(y(1))<=2, hold=hold+1; else, hold=0; end
    if y(10) || ~all(isfinite(y)) || hold>=round(0.05/Ts), break, end
end
trace=array2table([(1:j)'*Ts,data(1:j,:)],...
    'VariableNames',['time_s',cellstr(labels)]);
metricParams=p;
if trace.time_s(end)<p(21)
    metricParams(21)=trace.time_s(end);
end
r=dc_metrics(trace,metricParams,initial);
r.end_after_brake_s=trace.time_s(end)-p(21);
r.peak_current_A=max(trace.i_within_step_A);
r.peak_brake_torque_Nm=max(trace.abs_torque_within_step_Nm);
braking=trace.time_s>=p(21);
r.phase_equiv_rms_A=sqrt(mean(trace.i_peak_A(braking).^2)/2);
r.I2t_A2s=sum(trace.i_peak_A(braking).^2)/2*Ts;
r.pulse_heat_J=max(trace.pulse_heat_J);
r.flux_Wb=max(trace.flux_within_step_Wb);
r.constraint_code=trace.constraint_code(end);
r.safe=~r.trip && isfinite(r.stop_s) && r.peak_V<=p(17) && all(isfinite(trace{end,:}));
r.I_limit=p(26); r.T_limit=p(27); r.guard=p(28);
r.soft_V=p(29); r.width_or_horizon=p(30); r.delay_ticks=p(31);
r.pulse_limit_J=p(32); r.sense_tau=p(22);
end
