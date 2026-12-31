function S=compare_mppt
% Averaged converter with sampled control. Both algorithms use same plant.
h=50e-6;N=40000;L=470e-6;C=470e-6;R=.016;
G=[1000 600 800 1000];temp=[25 25 45 65];K=N/4;
t=(0:N-1)'*h;idx=floor((0:N-1)'/K)+1;
ideal=zeros(4,1);opt=ideal;
for k=1:4,[opt(k),~,ideal(k)]=pv_peak(G(k),temp(k));end
best=ideal(idx);Y=zeros(N,6);A=[];
for method=1:2
 v=280;i=pv_current(v,G(1),temp(1));ref=v;dir=1;z=0;r=0;
 for n=1:N
  k=idx(n);a=pv_current(v,G(k),temp(k));
  if mod(n-1,200)==0
   if n>1
    dv=v-oldV;di=a-oldI;
    if method==1
     if a*v<oldV*oldI,dir=-dir;end
    else
     if abs(dv)<.01
       if abs(di)<.002,dir=0;else,dir=sign(di);end
     else
       slope=a+v*di/dv;
       if abs(slope)<.4,dir=0;else,dir=sign(slope);end
     end
    end
   end
   oldV=v;oldI=a;ref=max(180,min(345,ref+2*dir));
  end
  col=(method-1)*3;Y(n,col+(1:3))=[v v*a ref];
  e=v-ref;w=2*pi*160;raw=a+1.8*w*C*e+z;iref=min(78,max(0,raw));
  z=z+h*(w*w*C*e+w*(iref-raw));wi=2*pi*1000;
  u=wi*L*(iref-i)+r;d=max(.02,min(.75,1-(v-u)/400));
  r=r+h*(wi*R*(iref-i)+wi*(v-400*(1-d)-u));
  % Explicit midpoint integration of mean port dynamics with held duty.
  im=i+h/2*(v-(1-d)*400-R*i)/L;vm=v+h/2*(a-i)/C;
  i=max(0,i+h*(vm-(1-d)*400-R*im)/L);
  v=v+h*(pv_current(vm,G(k),temp(k))-im)/C;
 end
 p=Y(:,col+2);steady=[];
 for k=1:4
   w=(k*K-1999):(k*K);steady(k)=100*mean(p(w))/ideal(k);
 end
 A(end+1,:)=[sum(p)*h/3600 sum(best)*h/3600 100*sum(p)/sum(best) steady];
end
S=array2table(A,'VariableNames',{'Captured_Wh','Available_Wh','Dynamic_pct','Stage1_pct','Stage2_pct','Stage3_pct','Stage4_pct'},'RowNames',{'PO','INC'});
disp(S);writetable(S,'MPPT_metrics.csv','WriteRowNames',true)
q=1:20:N;trace=[t G(idx)' temp(idx)' opt(idx) best Y];
writetable(array2table(trace(q,:),'VariableNames',{'Seconds','G_Wm2','Cell_C','Vopt','Popt_W','PO_V','PO_W','PO_ref','INC_V','INC_W','INC_ref'}),'MPPT_trace.csv')
figure('Color','w','Position',[50 60 1100 750]);tiledlayout(3,1,'TileSpacing','compact','Padding','compact')
nexttile;plot(t,best/1000,'k--',t,Y(:,2)/1000,t,Y(:,5)/1000,'LineWidth',1.2);ylabel('PV power (kW)');title('Matched MPPT experiments  |  averaged boost, 400 V bus');legend('Available','P&O','Incremental conductance','Location','best')
nexttile;plot(t,opt(idx),'k--',t,Y(:,1),t,Y(:,4),'LineWidth',1.2);ylabel('PV voltage (V)')
nexttile;plot(t,100*Y(:,2)./best,t,100*Y(:,5)./best,'LineWidth',1.2);ylabel('Tracking (%)');xlabel('Time (s)')
for j=1:3,nexttile(j);grid on;xlim([0 2]);end
exportgraphics(gcf,'MPPT.png','Resolution',130)
end
