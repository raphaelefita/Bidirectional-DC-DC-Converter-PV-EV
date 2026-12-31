function [d,served,cmd]=dispatch(x,w,g)
persistent z high low
if isempty(z),z=zeros(2,1);high=false;low=false;end
if x(5)>=89.99995,high=true;elseif x(5)<89.9998,high=false;end
if x(5)<=20.00005,low=true;elseif x(5)>20.0002,low=false;end
lo=-100;hi=180;served=w(3);vb=x(4);sunA=g*x(2);
if high,lo=0;end
if low
 hi=0;served=min(served,max(0,sunA*vb+850*(vb-400)));
end
[d,cmd,zz]=pack_pi(pack_ocv(x(5)),x(3),vb,served/max(100,vb)-sunA,400,lo,hi,z);
z=zz;
end
