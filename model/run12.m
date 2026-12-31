function run12(mode)
% One entry point. Use run12('all') for a full simulation rerun.
if nargin==0,mode='review';end
root=fileparts(mfilename('fullpath'));old=pwd;back=onCleanup(@()cd(old));cd(root)
assert(ismember(string(mode),["review","grid","drive","switch","all"]))
if any(strcmp(mode,{'all','grid'})),grid12;end
if any(strcmp(mode,{'all','drive'})),drive12;brake_blend;end
if any(strcmp(mode,{'all','switch'})),test12;end
losses12;
N=cell(9,1);D=zeros(9,13);
for j=1:9
 x=load(sprintf('case%d.mat',j));
 t=x.t;v=x.v;i=x.i;d=x.dump;
 assert(all(isfinite([v i d]),'all') && all(d>=0))
 w=t>=.018 & t<=.022;
 z=trapz(t(w),x.a(w).*v(w))/(t(find(w,1,'last'))-t(find(w,1)))/1000;
 N{j}=x.name;
 D(j,:)=[x.soc x.amp min(v) max(v) min(i) max(i) trapz(t,v.*d) max(v.*d)/1000 z min(min(v)-392,408-max(v)) min(100+min(i),180-max(i)) max(x.brake)/1000 t(end)*1000];
end
S=array2table(D,'RowNames',N,'VariableNames',{'SOC','Pulse_A','Min_V','Max_V','Min_A','Max_A','Resistor_J','PeakSink_kW','MeanCommandedBus_kW','Margin_V','Margin_A','PeakBrakeEq_kW','Duration_ms'});
S.Pass=S.Margin_V>=0 & S.Margin_A>=0;disp(S(:,{'Max_V','Min_A','Resistor_J','Pass'}))
writetable(S,'Switch12.csv','WriteRowNames',true)
assert(all(S.Pass) && S.Duration_ms(4)>=112)
assert(abs(D(1,4)-D(5,4))<.01 && abs(D(1,5)-D(5,5))<.01)
C=readtable('Drive12.csv');G=readtable('Grid12.csv');
assert(all(abs(C.Residual_kWh)<1e-6) && all(C.Shortfall_kWh<1e-6))
assert(all(G.Min_V>=392 & G.Max_V<=408))
disp('Saved result checks passed')
f=figure('Color','w','Position',[30 30 1120 740]);tiledlayout(2,2,'TileSpacing','compact','Padding','compact')
colors=[.05 .29 .49;0 .5 .4;.8 .33 .1];
for k=1:3
 nexttile
 for j=[1 8 9]
  x=load(sprintf('case%d.mat',j));w=x.t>=.0148 & x.t<=.0175;
  vals=[x.v -x.i x.v.*x.dump/1000];
  plot(1000*x.t(w)-15,vals(w,k),'Color',colors(max(1,j-6),:));hold on
 end
 grid on;xlabel('Time from injection (ms)')
 if k==1,title('DC link');ylabel('V');yline(408,'--','HandleVisibility','off');legend('30 A','40 A','60 A','Location','best')
 elseif k==2,title('Charging current');ylabel('A');yline(100,'--')
 else,title('Resistor dissipation');ylabel('kW');end
end
nexttile
x=load('case4.mat');w=x.t>=.011 & x.t<=.028;
plot(x.t(w)*1000-12,x.v(w),'Color',colors(1,:));grid on;yline(392,'--');yline(408,'--');ylim([390 410])
xlabel('Time from request (ms)');ylabel('V');title('Forced traction-to-braking transition')
exportgraphics(f,'Phase12.png','Resolution',150)
end
