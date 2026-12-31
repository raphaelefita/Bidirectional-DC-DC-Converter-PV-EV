function result=daily_energy
% Synthetic day, one-minute energy accounting, not a dynamic voltage run.
h=(0:1439)'/60;sun=max(0,sin(pi*(h-6)/12));
G=1000*sun.*(1-.55*exp(-((h-13.4)/.47).^2));T=25+.034*G;
load=5000+3000*(h>=6 & h<9)+2000*(h>=9 & h<17)+7000*(h>=17 & h<22);
load(h>=18 & h<18.5)=25000;
avail=zeros(size(h));pv=avail;bat=avail;curt=avail;shed=avail;I=avail;
soc=zeros(1441,1);soc(1)=60;R=.05312+.05;
for k=1:1440
 [~,~,p]=pv_peak(G(k),T(k));avail(k)=.98*p;
 delta=load(k)-avail(k);E=pack_ocv(soc(k));
 i=2*delta/(E+sqrt(E^2-4*R*delta));
 % Reserve sufficient coulombs for this minute and enforce command bounds.
 I(k)=min([180 (soc(k)-20)*60 max([-100 (soc(k)-90)*60 i])]);
 bat(k)=(E-R*I(k))*I(k);soc(k+1)=soc(k)-I(k)/60;
 shed(k)=max(0,delta-bat(k));curt(k)=max(0,bat(k)-delta);
 pv(k)=avail(k)-curt(k);
end
served=load-shed;
assert(max(abs(pv+bat-served))<1e-6 && min(soc)>=20-1e-9 && max(soc)<=90+1e-9)
E=@(x)sum(x)/60000;
result=array2table([E(load),E(served),E(shed),100*E(served)/E(load),E(avail),E(pv),E(curt),E(max(0,bat)),E(max(0,-bat)),soc(1),soc(end),sum(shed>1),sum(curt>1)],'VariableNames',{'Demand_kWh','Served_kWh','Shed_kWh','Served_pct','PVpotentialBus_kWh','PVusedBus_kWh','CurtailBus_kWh','DischargeBus_kWh','ChargeBus_kWh','InitialSOC','FinalSOC','Shed_min','Curtail_min'});
disp(result);writetable(result,'Day_totals.csv')
writetable(array2table([h G T load avail pv bat I served shed curt soc(1:end-1) soc(2:end)],'VariableNames',{'Hour','Sun_Wm2','Cell_C','Demand_W','PotentialPVbus_W','PVbus_W','BatteryBus_W','Pack_A','Served_W','Shed_W','Curtail_W','SOCstart','SOCend'}),'Day_trace.csv')
figure('Color','w','Position',[50 60 1050 750]);tiledlayout(3,1,'TileSpacing','compact','Padding','compact')
nexttile;stairs(h,[load pv served]/1000,'LineWidth',1.6);ylabel('Power (kW)');legend('Demand','PV on bus','Served','Location','northeast');title('Illustrative islanded day  |  synthetic profiles, no backup supply')
nexttile;plot([h;24],soc,'LineWidth',1.8);ylabel('Battery SOC (%)');yline(20,':');yline(90,':');ylim([15 95])
nexttile;area(h,[shed curt]/1000,'LineStyle','none');ylabel('Power (kW)');legend('Unserved demand','Curtailed PV','Location','northwest');xlabel('Hour of day')
for j=1:3,nexttile(j);xlim([0 24]);xticks(0:2:24);grid on;end
exportgraphics(gcf,'Day.png','Resolution',135)
end
