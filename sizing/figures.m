function figures
load('results.mat','rows','Zs','pair','IDs')
x=20:4:48;y=1:10;
figure('Color','w','Position',[60 60 1250 700]);tiledlayout(1,2,'TileSpacing','compact','Padding','compact')
for k=1:2
 nexttile;R=rows(6:end,12,1);
 if k==2,R=min(rows(6:end,12,:),[],3);end
 M=reshape(R,8,10)';imagesc(x,y,M);set(gca,'YDir','normal','XTick',x,'YTick',y,'FontSize',10);clim([35 100]);colormap(interp1([0 .45 .83 1],[.98 .94 .84;.89 .77 .46;.32 .65 .62;.02 .23 .33],linspace(0,1,128)));
 xlabel('PV capacity (kWp)');ylabel('Parallel 29.88 kWh packs')
 if k==1,title('Base day   |   demand served (%)');else,title('Worst of four days   |   demand served (%)');end
 for a=1:10
  for b=1:8
   v=M(a,b);c=[.08 .13 .17];if v>90,c=[1 1 1];end
   label=sprintf('%.1f',v);if v==100,label='100';elseif v>99.95,label='>99.9';end
   text(x(b),a,label,'HorizontalAlignment','center','Color',c,'FontSize',9)
  end
 end
 q=IDs(2*k-1)+5;rectangle('Position',[pair(q,1)-1.95 pair(q,2)-.47 3.9 .94],'EdgeColor',[1 .42 .18],'LineWidth',3);
end
sgtitle('Energy coverage by array and battery size   |   outline marks the PV-first 99% selection','FontWeight','bold')
exportgraphics(gcf,'Coverage.png','Resolution',135)
figure('Color','w','Position',[80 80 1090 780]);tiledlayout(3,1,'TileSpacing','compact','Padding','compact')
j=IDs(3)+5;h=(0:1439)'/60;
for k=1:2
 a=Zs{j,1+3*(k-1)};
 nexttile;stairs(h,a(:,[2 1 3])/1000,'LineWidth',1.45);grid on;xlim([0 24]);xticks(0:2:24);ylabel('Power (kW)')
 if k==1,title('40 kWp and 179.28 kWh  |  base day');legend('Demand','Available PV','Battery to bus','Location','southwest');else,title('20% less PV output and 10% higher demand');end
end
nexttile;plot(h,[Zs{j,1}(:,7) Zs{j,4}(:,7)],'LineWidth',1.7);xlim([0 24]);xticks(0:2:24);ylim([15 95]);grid on;yline(20,':');yline(90,':');xlabel('Time (hour)');ylabel('SOC (%)');legend('Base day','Combined stress','Location','northwest')
exportgraphics(gcf,'Dispatch.png','Resolution',135)
end
