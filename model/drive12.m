function drive12
load drive.mat p t
assert(numel(p)==180001 && max(abs(diff(t)-.01))<1e-8)
for j=1:2
 [A,M]=cycle12(p/j,.97,60);
 M([7:14 16:18])=M([7:14 16:18])*j;
 Q(j,:)=[j 29.88*j M];
 fprintf('%d channel(s) %.7f kWh saved, %.7f kWh clipped DC\n',j,M(10),M(13))
 if j==1
  B=[t(2:end) A(:,1) A(:,7)/1000 A(:,8)/1000 A(:,12)/970];
  writetable(array2table(B(B(:,5)>1e-8,:),'VariableNames',{'End_s','SOC','MotorRegen_kW','DCaccepted_kW','BrakeEquivalent_kW'}),'BrakeIntervals.csv')
 end
end
T=array2table(Q,'VariableNames',{'Channels','Pack_kWh','Eta','EndSOC','Vmin','Vmax','Imin_each','Imax_each','MotorDrive_kWh','MotorRegen_kWh','BusRegen_kWh','Stored_kWh','Draw_kWh','Heat_kWh','DCclip_kWh','Shortfall_kWh','Recovery_pct','Residual_kWh','Shunt_J','PeakBrakeEq_W'});
T.BrakeEq_Wh=T.DCclip_kWh*1000/.97;
assert(max(abs(T.MotorRegen_kWh-T.BusRegen_kWh/.97-T.BrakeEq_Wh/1000))<1e-7)
writetable(T,'Drive12.csv');disp(T)
end
