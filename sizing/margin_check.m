function margin_check
D=readtable('Profile.csv');profile=[D.PotentialPVbus_W D.Demand_W];r=[];
for pv=[40 44]
 for f=[.85 .81 .80 .79 .75 .73 .72 .70]
  M=cycle_day(profile,pv,6,f,1.1);
  r(end+1,:)=[pv f 1.1 M([5 6 8 11 12 14 16 17 18])];
 end
end
S=array2table(r,'VariableNames',{'PV_kWp','PVfactor','DemandFactor','Load_kWh','Potential_kWh','Curtailed_kWh','Shed_kWh','Served_pct','Shed_minutes','Start_pct','End_pct','Min_pct'});
disp(S);writetable(S,'Margin_check.csv')
end
