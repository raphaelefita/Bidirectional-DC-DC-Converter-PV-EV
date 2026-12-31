function run_grid
m='Solar_Battery_Grid';load_system(m);
soc=[60 89.999 20.001];names={'Normal','Upper','Lower'};metrics=[];stats=[];labels={};
for mode=1:3
 in=Simulink.SimulationInput(m);in=in.setBlockParameter([m '/Scenario'],'Value',num2str(mode));
 in=in.setBlockParameter([m '/Electrical states'],'InitialCondition',sprintf('[308;0;0;400;%.6f]',soc(mode)));
 out=sim(in);A=squeeze(out.gridLog.Data);if size(A,1)==17,A=A';end
 t=out.gridLog.Time(:);Y=grid_reference(mode);err=max(abs(Y(:)-A(:)));
 fprintf('Maximum difference %s %.9g\n',names{mode},err)
 assert(size(A,1)==24000 && all(isfinite(A(:))))
 b=A(:,7);s=A(:,8);pv=A(:,10);bat=A(:,12);served=A(:,13);shed=A(:,3)-served;avail=zeros(size(t));
 for k=1:6
   w=(1:4000)+4000*(k-1);q=w(end-999:end);
   [~,~,p]=pv_peak(A(w(1),1),A(w(1),2));avail(w)=p;
   v=b(w);last=find(abs(v-400)>8,1,'last');
   if isempty(last),settle=0;elseif last==4000,settle=NaN;else,settle=last*.05;end
   metrics(end+1,:)=[(k-1)*200 A(w(1),1:3) p mean(A(q,9)) mean(pv(q)) mean(bat(q)) mean(served(q)) mean(shed(q)) min(v) max(v) mean(b(q)) settle s(w(end))];
   labels{end+1,1}=sprintf('%s_%d',names{mode},k);
 end
 balance=sum(pv(1:end-1)+bat(1:end-1)-served(1:end-1))*5e-5-.0005*(b(end)^2-b(1)^2);
 stats(end+1,:)=[min(b) max(b) min(s) max(s) sum(shed)*5e-5/3600 sum(A(:,15))*0.05 balance err];
 disp(stats(end,:))
 headers={'Time_s','Sun_Wm2','Cell_C','Requested_W','PV_V','PV_inductor_A','Battery_A','Bus_V','SOC_pct','Array_W','PV_bus_W','Pack_terminal_W','Battery_bus_W','Served_W','CurrentRef_A','CurtailFlag','PV_fraction','Battery_fraction','Shed_W','AvailablePV_W'};
 j=1:10:length(t);writetable(array2table([t(j) A(j,:) shed(j) avail(j)],'VariableNames',headers),[names{mode} '_trace.csv'])
 figure('Color','w','Position',[45 45 1100 810]);tiledlayout(4,1,'TileSpacing','compact','Padding','compact')
 ms=t*1000;nexttile;plot(ms,b,'LineWidth',1.15);hold on;yline(392,':');yline(408,':');ylabel('Bus (V)');title([names{mode} ' scenario  |  initial SOC ' num2str(soc(mode),'%.3f') '%'])
 nexttile;plot(ms,[pv bat A(:,3)]/1000,'LineWidth',1.45);ylabel('Power (kW)');legend('PV to bus','Battery to bus','Requested load','Location','eastoutside')
 nexttile;plot(ms,[served shed max(0,avail-A(:,9))]/1000,'LineWidth',1.25);ylabel('Power (kW)');legend('Served','Shed','Unused PV potential','Location','eastoutside')
 nexttile;plot(ms,s,'LineWidth',1.55);ylabel('SOC (%)');xlabel('Time (ms)')
 for k=1:4,nexttile(k);grid on;xlim([0 1200]);end
 exportgraphics(gcf,[names{mode} '.png'],'Resolution',135)
end
M=array2table(metrics,'RowNames',labels,'VariableNames',{'Start_ms','Sun_Wm2','Cell_C','Requested_W','Available_W','Array_W','PV_bus_W','Battery_bus_W','Served_W','Shed_W','Min_V','Max_V','Final_V','Settle_ms','End_SOC_pct'});
writetable(M,'Stages.csv','WriteRowNames',true);
S=array2table(stats,'RowNames',names,'VariableNames',{'Min_V','Max_V','Min_SOC','Max_SOC','Unserved_Wh','Curtailing_ms','BalanceResidual_J','MaxModelDifference'});
disp(S);writetable(S,'Summary.csv','WriteRowNames',true);
assert(all(stats(:,3)>=20)&all(stats(:,4)<=90)&all(stats(:,1)>380)&all(stats(:,2)<420))
end
