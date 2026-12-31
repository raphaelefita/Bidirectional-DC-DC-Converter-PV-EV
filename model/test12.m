function test12(ids)
if nargin==0,ids=1:9;end
m='EV_Protected';load_system(m);
cases={'Pulse30','Brake','Traction','Reverse','PulseFine','LowSOC','HighSOC','Pulse40','Pulse60'};
modes=[1 1 2 3 1 1 1 1 1];amplitudes=[30 0 0 0 30 30 30 40 60];
s=58.3372322766187*ones(1,9);s([3 6 7])=[54.6703516651234 21 89];
for j=ids
 fprintf('Starting %s\n',cases{j});
 in=Simulink.SimulationInput(m);
 in=in.setBlockParameter([m '/SOC percent'],'InitialCondition',num2str(s(j),16));
 in=in.setBlockParameter([m '/Mode'],'Value',num2str(modes(j)));
 in=in.setBlockParameter([m '/Edge1'],'After',num2str(amplitudes(j)));
 in=in.setBlockParameter([m '/Edge2'],'After',num2str(-amplitudes(j)));
 if j==5,in=in.setModelParameter('MaxStep','2.5e-7');end
 if j==4,in=in.setModelParameter('StopTime','0.115');end
 out=sim(in);t=out.busV.Time(:);v=out.busV.Data(:);i=out.indA.Data(:);
 assert(isequal(t,out.indA.Time(:)) && t(end)>=.03-1e-10)
 a=align(out.loadA,t);dump=align(out.dumpA,t);brake=align(out.brakeW,t);
 name=cases{j};soc=s(j);amp=amplitudes(j);
 fprintf('%s V %.4f..%.4f A %.4f..%.4f dissipation %.4f J\n',name,min(v),max(v),min(i),max(i),trapz(t,v.*dump))
 save(sprintf('case%d.mat',j),'name','soc','amp','t','v','i','a','dump','brake')
end
end
function y=align(z,t)
[u,k]=unique(z.Time(:),'last');y=interp1(u,z.Data(k),t,'previous','extrap');y=y(:);
end
