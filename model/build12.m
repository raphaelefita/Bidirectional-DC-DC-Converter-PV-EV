function build12
m='EV_Protected';assert(~isfile([m '.slx']))
load_system('Pulse2');save_system('Pulse2',m);load_system(m)
g=find(sfroot,'-isa','Stateflow.EMChart','Path',[m '/SOC limits']);
g.Script=sprintf('%s\n%s\n%s\n%s',fileread('manage.m'),fileread('pack_ocv.m'),fileread('supervise.m'),fileread('shunt.m'));
h=find(sfroot,'-isa','Stateflow.EMChart','Path',[m '/Test profile']);
h.Script=fileread('request12.m');
add_block('simulink/Sources/Constant',[m '/Mode'],'Value','1','Position',[-730 -100 -690 -65]);
add_line(m,'Mode/1','Test profile/2','autorouting','on')
set_param([m '/Injected current'],'Inputs','+++-');
add_line(m,'SOC limits/4','Injected current/4','autorouting','on')
names={'dumpA','brakeW'};
for j=1:2
 add_block('simulink/Sinks/To Workspace',[m '/' names{j}],'VariableName',names{j},'SaveFormat','Timeseries','MaxDataPoints','inf','Position',[-375 10+55*j -265 40+55*j])
 add_line(m,['SOC limits/' num2str(3+j)],[names{j} '/1'],'autorouting','on')
end
save_system(m);close_system(m,0)
end
