function [v,i,p,o,s]=pv_peak(g,t)
if g<=0,v=0;i=0;p=0;o=0;s=0;return;end
l=0;h=420;
for k=1:45
 u=(l+h)/2;
 if pv_current(u,g,t)>0,l=u;else,h=u;end
end
o=(l+h)/2;s=pv_current(0,g,t);
v=fminbnd(@(x)-x*pv_current(x,g,t),0,o);i=pv_current(v,g,t);p=v*i;
end
