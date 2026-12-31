function [g,capFlag]=solar_control(t,x,w)
% g is boost output conduction fraction. P&O every 10 ms.
persistent z r ref dir oldP high
if isempty(z),z=0;r=0;ref=308;dir=1;oldP=0;high=false;end
if x(5)>=89.99995,high=true;elseif x(5)<89.9998,high=false;end
h=50e-6;vp=x(1);i=x(2);vb=x(4);a=pv_current(vp,w(1),w(2));
if w(1)==0
 g=1;capFlag=0;z=0;r=0;oldP=0;return
end
if mod(round(t/h),200)==0 && ~high
 if a*vp<oldP,dir=-dir;end
 oldP=a*vp;ref=max(200,min(345,ref+2*dir));
end
wv=2*pi*160;wi=2*pi*1000;C=470e-6;
e=vp-ref;raw=a+1.8*wv*C*e+z;limit=78;
if high
 % Bus error reduces PV extraction at full charge. MPP is no longer required.
 limit=min(78,max(0,(w(3)+850*(400-vb))/max(150,vp)));
end
capFlag=double(limit<78 && raw>=limit);
cmd=min(limit,max(0,raw));z=z+h*(wv^2*C*e+wv*(cmd-raw));
u=470e-6*wi*(cmd-i)+r;g=min(.99,max(.2,(vp-u)/max(vb,100)));
r=r+h*(wi*.016*(cmd-i)+wi*(vp-g*vb-u));
end
