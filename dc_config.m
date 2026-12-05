function [p,x,labels] = dc_config(parameterFile,mode,J,w0,stopRamp,C,brakePower,backdrive)
% Reuse the ACIM parameters and units from data/matlab.mat.
a = load(parameterFile,'Rs','Rr','Ls','Lr','Lm','np','Ts');
p = [a.Rs,a.Rr,a.Ls,a.Lr,a.Lm,a.np,a.Ts,J,w0,stopRamp,C,600,...
    200,brakePower,840,700,780,760,mode,backdrive,0.10,0.001,1,1.0,1.0];
% alpha-beta current, rotor flux, mechanical speed, capacitor energy,
% speed PI integral, complex current PI integral, held speed reference,
% last bridge current, pause state, then energy integrals and measured Vdc.
flux = 0.8;
x = zeros(24,1);
x([1,3,5,6,10,24])=[flux/a.Lm;flux;w0;0.5*C*600^2;w0;600];
labels = ["w_rad_s","w_ref_rad_s","vdc_V","pinv_W","pbrake_W","psource_W",...
    "torque_Nm","i_peak_A","duty","trip","e_source_J","e_brake_J","e_regen_J",...
    "e_copper_J","e_load_J","e_kinetic_J","e_magnetic_J","e_cap_J","iq_A",...
    "brake_limited","hold","vdc_peak_in_period_V","p_command_W","p_reserve_W"];
end
