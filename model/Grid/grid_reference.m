function A=grid_reference(mode)
clear dispatch solar_control
s=[60 89.999 20.001];x=[308;0;0;400;s(mode)];
A=zeros(24000,17);
for k=1:24000
 t=(k-1)*50e-6;w=grid_test(t,mode);
 [g,flag]=solar_control(t,x,w);
 [d,p,cmd]=dispatch(x,w,g);
 [x,y]=grid_plant(x,w,g,d,p,cmd,flag);A(k,:)=y';
end
end
