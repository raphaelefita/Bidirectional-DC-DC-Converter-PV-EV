function [d,cmd,zNext]=pack_pi(voc,i,v,loadA,ref,lo,hi,z)
% Control updated once per 50 us cycle. OCV and estimated terminal voltage.
T=50e-6;Rbat=0.0128*83/20;Vb=max(1,voc-Rbat*i);
wi=2*pi*1000;wv=2*pi*160;
ev=ref-v;
raw=loadA*v/Vb+1.8*wv*1e-3/0.75*ev+z(1);
cmd=min(hi,max(lo,raw));ei=cmd-i;
u=150e-6*wi*ei+z(2);v=max(v,1);
d=min(.98,max(.02,(Vb-u)/v));
zNext=[z(1)+T*(wv^2*1e-3/.75*ev+wv*(cmd-raw));...
       z(2)+T*(.05*wi*ei+wi*(Vb-v*d-u))];
end
