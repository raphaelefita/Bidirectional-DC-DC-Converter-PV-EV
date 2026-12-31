function S=boost_report(out)
t=out.pvV.Time(:);v=out.pvV.Data(:);i=out.pvA.Data(:);il=out.indA.Data(:);j=out.busA.Data(:);
assert(isequal(t,out.indA.Time(:))&&isequal(t,out.pvA.Time(:)))
A=[];for g=[1000 600]
 if g==1000,stop=.020;else,stop=.050;end
 w=t>=stop-.003-1e-12 & t<stop-1e-12;avg=@(y)trapz(t(w),y(w))/(max(t(w))-min(t(w)));
 [~,~,p]=pv_peak(g,25);
 A(end+1,:)=[g avg(v) avg(i) avg(v.*i)/1000 p/1000 100*avg(v.*i)/p avg(out.busV.Data(:)) max(il(w))-min(il(w))];
end
S=array2table(A,'VariableNames',{'G_Wm2','ArrayV','ArrayA','Array_kW','Available_kW','Utilization_pct','Bus_V','Ripple_App'});
disp(S);writetable(S,'Boost.csv')
figure('Color','w','Position',[50 60 960 705]);tiledlayout(3,1,'TileSpacing','compact','Padding','compact')
nexttile;plot(t*1e3,v);ylabel('PV voltage (V)');title('Fixed duty boost  |  Irradiance falls from 1000 to 600 W/m^2')
nexttile;plot(t*1e3,v.*i/1e3);ylabel('PV power (kW)')
nexttile;plot(t*1e3,il);ylabel('Inductor (A)');xlabel('Time (ms)')
for k=1:3,nexttile(k);grid on;xlim([0 50]);end
exportgraphics(gcf,'Boost.png','Resolution',130)
end
