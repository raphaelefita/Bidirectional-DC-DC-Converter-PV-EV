function S=array_study
% Uniform-irradiance array study. NMOT is a held-out catalogue check.
A=[];data=[];climates=[0 200 400 600 800 1000];
for t=[25 35 41 45 55 65]
 for g=climates
   [v,i,p,o,s]=pv_peak(g,t);
   duty=0;if p>0,duty=1-v/400;end
   A(end+1,:)=[g t v i p/1000 o s duty v*duty/(470e-6*20000)];
   w=linspace(0,o,401)';a=pv_current(w,g,t);
   data=[data;g*ones(size(w)) t*ones(size(w)) w a w.*a/1000];
 end
end
S=array2table(A,'VariableNames',{'Irradiance_Wm2','Cell_C','Vmp_V','Imp_A','Pmp_kW','Voc_V','Isc_A','IdealDuty','Ripple_App'});
writetable(S,'PV_points.csv');writetable(array2table(data,'VariableNames',{'G_Wm2','Cell_C','V_V','I_A','P_kW'}),'PV_curves.csv')
disp(S(S.Cell_C==25 | S.Irradiance_Wm2==1000,:))
R=[308 64.95 20 368 69.25;289 51.95 15 348 55.75];
Q=A((A(:,1)==1000 & A(:,2)==25)|(A(:,1)==800 & A(:,2)==41),3:7);
disp(Q);assert(max(abs(Q(1,:)-R(1,:))./R(1,:))<.001);
V=array2table([R Q 100*(Q-R)./R],'RowNames',{'STC','NMOT'},'VariableNames',{'RefVmp','RefImp','RefkW','RefVoc','RefIsc','ModelVmp','ModelImp','ModelkW','ModelVoc','ModelIsc','VmpErrPct','ImpErrPct','PowerErrPct','VocErrPct','IscErrPct'});
writetable(V,'Catalogue_check.csv','WriteRowNames',true)
figure('Color','w','Position',[25 45 1160 810]);tiledlayout(2,2,'TileSpacing','compact','Padding','compact')
for panel=1:4
 nexttile;hold on;colors=lines(5);
 for j=1:5
  if panel<=2,g=200*j;t=25;tag=sprintf('%d W/m^2',g);else,g=1000;t=15+10*j;tag=sprintf('%d C',t);end
  idx=data(:,1)==g & data(:,2)==t;row=A(A(:,1)==g & A(:,2)==t,:);
  y=4+(mod(panel,2)==0);
  plot(data(idx,3),data(idx,y),'LineWidth',1.65,'Color',colors(j,:),'DisplayName',tag);
  plot(row(3),row(y),'o','Color',colors(j,:),'MarkerFaceColor',colors(j,:),'HandleVisibility','off')
 end
 grid on;xlim([0 385]);xlabel('Array voltage (V)')
 if mod(panel,2),ylabel('Current (A)');else,ylabel('Power (kW)');end
 if panel<=2,title('Irradiance sweep at 25 C');else,title('Cell temperature sweep at 1000 W/m^2');end
 if mod(panel,2)==0,legend('Location','northwest');end
end
exportgraphics(gcf,'Curves.png','Resolution',140)
end
