function [power,lo,hi,cap]=supervise(E,soc,P,v,prev)
R=.10312; V=max(v,200);
lo=-100*(soc<90);hi=180*(soc>20);
% Estimate half the triangular ripple at the charge boundary.
x=E+R*88;
halfRipple=max(0,x*(1-x/V)/(2*150e-6*20000));
cap=max(0,100-halfRipple-1.6)*(soc<90);
lo=-cap;floorP=-cap*(E+R*cap);
ceilP=.98*hi*(E-R*hi);
target=min(ceilP,max(floorP,P));
% 10 kW/ms, taper to 3 kW/ms on approach to maximum charge.
down=500;
if prev<floorP+3000 && target<prev,down=150;end
power=max(prev-down,min(prev+500,target));
% Charging cutback takes precedence over normal slew limits.
factor=min(1,max(0,(414-v)/8));
power=min(ceilP,max(floorP*factor,power));
end

