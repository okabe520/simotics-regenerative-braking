function [x,y] = p3_switching(x,p,u,d,powerReserve,powerRequest)
% Two-level SVPWM with centered zero-sequence. Exact switching edge placement,
% midpoint integration of the ACIM and bus energy within each constant state.
Ts=p(7); V=sqrt(2*x(6)/p(11));
phase=[real(u),(-real(u)+sqrt(3)*imag(u))/2,(-real(u)-sqrt(3)*imag(u))/2];
offset=-(max(phase)+min(phase))/2;
dabc=min(1,max(0,0.5+(phase+offset)/V));
edges=sort([0 (1-dabc)/2 (1+dabc)/2 1]);
Lsigma=p(3)-p(5)^2/p(4);
Rs=p(1); Rr=p(2); Lm=p(5); Lr=p(4);
k=Lm/Lr;
J=p(8);
i=complex(x(1),x(2)); psi=complex(x(3),x(4)); w=x(5); E=x(6);
logPower=zeros(1,6);
peak=V;
ipeak=abs(i); tpeak=0; fluxPeak=abs(psi);
brakePower=min(p(14),360+max(0,(p(32)-x(25))/Ts));
loadTorque=0;
if x(21)*Ts>=p(21), loadTorque=p(20); end
substeps=p(23);
torque=1.5*p(6)*k*imag(conj(psi)*i);
for edge=1:7
    len=edges(edge+1)-edges(edge);
    if len<=0, continue, end
    mid=0.5*(edges(edge+1)+edges(edge));
    g=(mid>(1-dabc)/2)&(mid<(1+dabc)/2);
    s=complex(2*double(g(1))-double(g(2))-double(g(3)),...
        sqrt(3)*(double(g(2))-double(g(3))))/3;
    h=Ts*len/substeps;
    for j=1:substeps
        [di,dp,dw,de,~,~]=rate(i,psi,w,E,s,d,loadTorque,Rs,Rr,Lm,Lr,k,Lsigma,J,p,brakePower);
        im=i+h*di/2; pm=psi+h*dp/2; wm=w+h*dw/2; em=E+h*de/2;
        [di,dp,dw,de,powers,torque]=rate(im,pm,wm,em,s,d,loadTorque,Rs,Rr,Lm,Lr,k,Lsigma,J,p,brakePower);
        i=i+h*di; psi=psi+h*dp; w=w+h*dw; E=E+h*de;
        if p(19)==0, E=0.5*p(11)*p(12)^2; end
        logPower=logPower+h*powers;
        peak=max([peak,sqrt(2*E/p(11)),sqrt(2*em/p(11))]);
        ipeak=max([ipeak,abs(im),abs(i)]);
        tpeak=max([tpeak,abs(torque),abs(1.5*p(6)*k*imag(conj(psi)*i))]);
        fluxPeak=max([fluxPeak,abs(pm),abs(psi)]);
    end
end
x(1:6)=[real(i);imag(i);real(psi);imag(psi);w;E];
x(11)=logPower(1)/(Ts*max(V,1));
x(13:17)=x(13:17)+logPower([2,3,4,5,6]).';
vf=sqrt(2*E/p(11));
x(24)=x(24)+min(1,Ts/p(22))*(vf-x(24));
x(25)=x(25)*(1-Ts/p(33))+max(0,logPower(3)-360*Ts);
code=double(peak>=p(15))+2*double(ipeak>p(26))+4*double(tpeak>p(27))+ ...
    8*double(x(25)>p(32)+1e-8)+16*double(fluxPeak>0.90);
if code~=0, x(22)=1; end
iq=imag(i*conj(psi))/max(abs(psi),1e-6);
y=[w;x(10);vf;logPower(1)/Ts;logPower(3)/Ts;logPower(2)/Ts;...
    torque;abs(i);d;x(22);x(13:17);0.5*J*w^2;...
    0.75*(Lsigma*abs(i)^2+abs(psi)^2/Lr);E;iq;...
    double(d>=min(0.95,p(14)*(p(13)*p(24))/max(x(24)^2,1))-1e-3);...
    x(12);peak;powerRequest;powerReserve;ipeak;tpeak;x(25);code;fluxPeak];
end

function [di,dp,dw,de,powers,torque] = rate(i,psi,w,E,s,d,loadTorque,Rs,Rr,Lm,Lr,k,Lsigma,J,p,brakePower)
V=sqrt(max(1,2*E/p(11)));
voltage=V*s;
dp=(Lm*i-psi)*Rr/Lr+1i*p(6)*w*psi;
di=(voltage-Rs*i-k*dp)/Lsigma;
torque=1.5*p(6)*k*imag(conj(psi)*i);
dw=(torque+loadTorque)/J;
pinv=1.5*real(voltage*conj(i));
if p(19)==0
    psource=pinv;
else
    % Diode-isolated Thévenin source, average rectifier DC equivalent.
    psource=V*max(0,(p(12)-V)/2);
end
pbrake=min(brakePower,d*V^2/(p(13)*p(24)));
pcu=1.5*(Rs*abs(i)^2+Rr*abs(psi/Lr-k*i)^2);
de=psource-pinv-pbrake;
if p(19)==0, de=0; end
powers=[pinv,psource,pbrake,max(0,-pinv),pcu,loadTorque*w];
end
