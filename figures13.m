function figures13
old=pwd;cd(fileparts(mfilename('fullpath')))
restore=onCleanup(@()cd(old));
G=readtable('evidence/Normal_trace.csv');load model/drive.mat t speed p
navy=[.08 .22 .36];green=[0 .46 .41];orange=[.8 .29 .08];
for k=1:3
 f=figure('Position',[30 30 1060 500],'Color','w');tiledlayout(2,1,'TileSpacing','compact','Padding','compact')
 switch k
 case 1
 nexttile;plot(G.Time_s,[G.Served_W G.PV_bus_W G.Battery_bus_W]/1000,'LineWidth',2);ylabel('Power (kW)');legend('Served load','PV output','Battery output','Location','eastoutside')
 nexttile;plot(G.Time_s,G.Bus_V,'Color',navy,'LineWidth',1.7);ylabel('DC bus (V)');ylim([390 410]);yline(408,'--');yline(392,'--');xlabel('Time (s)');n='microgrid';
 case 2
 nexttile;plot(t,speed*3.6,'Color',navy,'LineWidth',1.5);ylabel('Speed (km/h)')
 nexttile;plot(t,max(0,p)/1000,'Color',green);hold on;plot(t,min(0,p)/1000,'Color',orange);ylabel('Motor power (kW)');xlabel('Time (s)');n='wltp';
 case 3
 for h=1:2
 nexttile
 for j=[1 8 9]
  x=load(sprintf('model/case%d.mat',j));w=x.t>=.0148 & x.t<.0168;
  val=x.v;if h==2,val=-x.i;end
  plot(x.t(w)*1000-15,val(w),'LineWidth',1.35);hold on
 end
 if h==1,ylabel('DC bus (V)');yline(408,'--','HandleVisibility','off');legend('30 A','40 A','60 A','Location','eastoutside');else,ylabel('Charge current (A)');yline(100,'--');xlabel('Time from disturbance (ms)');end
 end
 n='disturbance';
 end
 for h=1:2,nexttile(h);box off;grid on;set(gca,'FontName','Arial','FontSize',14,'ColorOrder',[navy;green;orange]);if k==2,xlim([0 1800]);end;end
 exportgraphics(f,['figures/' n '.pdf'],'ContentType','vector')
 exportgraphics(f,['figures/' n '.png'],'Resolution',300)
end
end

