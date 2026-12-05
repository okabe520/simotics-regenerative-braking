function [u,d,x,powerReserve,powerRequest] = p3_controller(x,p)
% Switching-period FOC and brake supervisor. Parameters defined in dc_config.
Ts=p(7); V=sqrt(2*x(6)/p(11)); vSense=x(24);
R=p(13)*p(24);
brakePower=min(p(14),360+max(0,(p(32)-x(25))/Ts));
maxDuty=min(0.95,brakePower*R/max(vSense^2,1));
mode=p(19);
d=0;
if mode >= 2
    % Adapted from the documented v0.5.1 structure: estimated regenerative
    % bus current feedforward plus voltage ramp feedback before saturation.
    d=min(maxDuty,max(0,-x(11)*p(25)*p(13)/max(vSense,1) ...
        + max(0,(vSense-p(16))/(p(17)-p(16)))));
end
axis=complex(x(3),x(4))/max(hypot(x(3),x(4)),1e-6);
i=complex(x(1),x(2));
idq=i*conj(axis);
flux=abs(complex(x(3),x(4)));
Lsigma=p(3)-p(5)^2/p(4);
kt=1.5*p(6)*(p(5)/p(4))*max(flux,0.1);
slip=p(5)*p(2)*imag(idq)/(p(4)*max(flux,0.1));
freq=p(6)*x(5)+slip;

x(21)=x(21)+1;
braking=x(21)*Ts>=p(21);
rate=p(9)/p(10);
if mode==3 && braking
    % Mature stop-and-resume strategy (V1000 L3-04 principle).
    if vSense>=p(29), x(12)=1; elseif vSense<=p(29)-p(30), x(12)=0; end
    if x(12)
        x(10)=max(0,x(5));
    end
elseif mode==5 && braking
    % Voltage feedback uses present bus voltage to continuously retard the
    % ramp, in the spirit of the documented intelligent stall prevention.
    scale=min(1,max(-1,(p(29)-vSense)/p(30)));
    rate=rate*scale;
    if scale<0
        x(10)=max(x(10),max(0,x(5)-1));
    end
end
if braking && x(12)==0, x(10)=min(p(9),max(0,x(10)-rate*Ts)); end
idRef=0.8/p(5);
% Fixed-flux outer loop retains the coursework structure. Gains and
% explicit anti-windup are adapted to this amplitude-invariant sampled plant.
fluxErr=0.8-flux;
idRef=min(4.5,max(0.5,idRef+3*fluxErr));
wBW=2*pi*9;
kpW=1.4*wBW*p(8)/kt;
kiW=wBW^2*p(8)/kt;
ew=x(10)-x(5);
qRequest=kpW*ew+x(7);
iqMax=min(sqrt(max(0,(p(26)-p(28))^2-idRef^2)),max(0,(p(27)-p(34))/kt));
iqMin=-iqMax;
powerRequest=max(0,-qRequest*kt*max(x(5),0));
powerReserve=min(brakePower,0.95*vSense^2/R);
if mode>=4 && mode~=5 && braking
    % Share braking burden with the resistor. Reserve capacitor headroom at
    % a 30 ms horizon and derate the sink estimate for bounded uncertainty.
    headroom=0.5*p(11)*(p(29)^2-vSense^2);
    powerReserve=max(0,0.88*powerReserve+headroom/p(30));
    % Allow the small and well-observed steady copper loss contribution.
    copper=min(70,1.5*p(1)*abs(i)^2);
    if mode==6
        % Match the guaranteed sink to the actual chopper ramp and budget.
        % Rotor-flux orientation gives estimated copper loss at settled iq.
        % Use the lower branch of the torque-to-net-power parabola.
        copper0=1.5*p(1)*idRef^2;
        b=1.5*(p(1)+p(2)*(p(5)/p(4))^2)/kt^2;
        speed=max(x(5),0);
        cap=kt*iqMax;
        grossAtCap=speed*cap-b*cap^2-copper0;
        vertex=speed/(2*b);
        tTest=min(cap,vertex);
        if speed*tTest-b*tTest^2-copper0>powerReserve
            a=powerReserve+copper0;
            cap=2*a/(speed+sqrt(max(0,speed^2-4*b*a)));
        elseif grossAtCap<=powerReserve
            cap=kt*iqMax;
        end
        if V>=p(29)
            cap=min(cap,kt*iqMax*max(0,(p(17)-V)/(p(17)-p(29))));
        end
        iqMin=-cap/kt;
    else
    iqMin=max(iqMin,-(powerReserve+copper)/(kt*max(x(5),10)));
    end
end
qRef=min(iqMax,max(iqMin,qRequest));
% Common slew limit gives the inner loop time to track the constraint.
qRef=max(x(27)-0.10,min(x(27)+0.10,qRef));
qRef=min(iqMax,max(iqMin,qRef));
x(27)=qRef;
x(7)=x(7)+Ts*(kiW*ew+wBW*(qRef-qRequest));
ci=complex(x(8),x(9));
error=complex(idRef,qRef)-idq;
ibw=2*pi*270;
feedforward=p(1)*idq+1i*freq*(Lsigma*idq+p(5)/p(4)*flux);
raw=feedforward+Lsigma*ibw*error+ci;
sat=raw*min(1,0.98*V/sqrt(3)/max(abs(raw),1e-8));
ci=ci+Ts*(p(1)*ibw*error+ibw*(sat-raw));
x(8)=real(ci); x(9)=imag(ci);
u=sat*axis;
if p(31)>0
    last=28+3*(p(31)-1);
    delayed=x(last:last+2);
    x(31:55)=x(28:52);
    x(28:30)=[real(u);imag(u);d];
    if x(21)>p(31)
        u=complex(delayed(1),delayed(2));
        d=delayed(3);
    end
end
end
