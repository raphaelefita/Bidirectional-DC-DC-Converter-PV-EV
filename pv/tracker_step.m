function point=tracker_step(time,G,T,method)
% Averaged boost and sampled tracker, one 50 us integration step per tick.
persistent v i ref dir z r oldV oldI
h=50e-6;L=470e-6;C=470e-6;R=.016;
if isempty(v)
 v=280;i=pv_current(v,G,T);ref=v;dir=1;z=0;r=0;oldV=0;oldI=0;
end
n=round(time/h)+1;a=pv_current(v,G,T);
  if mod(n-1,200)==0
   if n>1
    dv=v-oldV;di=a-oldI;
    if method==1
     if a*v<oldV*oldI,dir=-dir;end
    else
     if abs(dv)<.01
       if abs(di)<.002,dir=0;else,dir=sign(di);end
     else
       slope=a+v*di/dv;
       if abs(slope)<.4,dir=0;else,dir=sign(slope);end
     end
    end
   end
   oldV=v;oldI=a;ref=max(180,min(345,ref+2*dir));
  end
  point=[v;v*a;ref];
  e=v-ref;w=2*pi*160;raw=a+1.8*w*C*e+z;iref=min(78,max(0,raw));
  z=z+h*(w*w*C*e+w*(iref-raw));wi=2*pi*1000;
  u=wi*L*(iref-i)+r;d=max(.02,min(.75,1-(v-u)/400));
  r=r+h*(wi*R*(iref-i)+wi*(v-400*(1-d)-u));
  % Explicit midpoint integration of mean port dynamics with held duty.
  im=i+h/2*(v-(1-d)*400-R*i)/L;vm=v+h/2*(a-i)/C;
  i=max(0,i+h*(vm-(1-d)*400-R*im)/L);
  v=v+h*(pv_current(vm,G,T)-im)/C;
end
