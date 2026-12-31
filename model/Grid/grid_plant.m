function [next,report]=grid_plant(x,w,g,d,served,cmd,capFlag)
% State: PV capacitor voltage, solar inductor A, battery inductor A,
% DC bus capacitor voltage, stored charge in percent.
h=50e-6;
k1=f(x,w,g,d,served);k2=f(x+h*k1/2,w,g,d,served);
k3=f(x+h*k2/2,w,g,d,served);k4=f(x+h*k3,w,g,d,served);
next=x+h*(k1+2*k2+2*k3+k4)/6;
next(2)=max(0,next(2));
a=pv_current(x(1),w(1),w(2));bat=pack_ocv(x(5))-.05312*x(3);
report=[w;x;x(1)*a;g*x(2)*x(4);bat*x(3);d*x(3)*x(4);served;cmd;capFlag;g;d];
end
function dx=f(x,w,g,d,p)
vp=x(1);i=max(0,x(2));ib=x(3);v=x(4);
di=(vp-g*v-.016*i)/470e-6;
if x(2)<=0 && di<0,di=0;end
dx=[(pv_current(vp,w(1),w(2))-i)/470e-6;di;...
 (pack_ocv(x(5))-.10312*ib-d*v)/150e-6;...
 (g*i+d*ib-p/max(v,100))/.001;-ib/3600];
end
