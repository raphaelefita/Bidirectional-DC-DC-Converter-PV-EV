function losses12
% Candidate module estimate. Wolfspeed CAB006A12GM4 rev 2 p.2.
% Constant 400 V. One hard switching pair per PWM period.
Y=[];E=pack_ocv(60);
for temp=[25 150]
 if temp==25,r=.0055;else,r=.0084;end
 for scale=[.5 1 2]
  for target=[50000 43570 -27446 -31328.48]
   l=-100;h=180;
   for n=1:50
    i=(l+h)/2;
    D=(E-(.05312+.049+r)*i)/400;
    pp=400*D*(1-D)/(150e-6*20000);
    sq=i*i+pp*pp/12;
    cond=r*sq;coil=.049*sq;
    esr=.003*(D*(1-D)*i*i+D*pp*pp/12);
    sw=.0034*20000*abs(i)/200*400/600*scale;
    total=cond+coil+esr+sw;
    terminal=E*i-.05312*sq;bus=terminal-total;
    if bus>target,h=i;else,l=i;end
   end
   if bus>0,eff=bus/terminal;else,eff=terminal/bus;end
   Y(end+1,:)=[temp scale target/1000 bus/1000 i abs(i)+pp/2 cond sw coil esr total 100*eff abs(bus-target)<.01 abs(i)+pp/2<=100+80*(i>0)];
  end
 end
end
T=array2table(Y,'VariableNames',{'Junction_C','EnergyScale','Target_kW','Bus_kW','Mean_A','PeakAbs_A','Conduction_W','Switching_W','Winding_W','ESR_W','Total_W','Efficiency_pct','MeanFeasible','PeakFeasible'});
writetable(T,'Losses12.csv');disp(T(T.EnergyScale==1,:))
end
