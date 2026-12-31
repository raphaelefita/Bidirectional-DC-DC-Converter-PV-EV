function build_trackers
m='PV_Trackers';assert(~bdIsLoaded(m)&&~isfile([m '.slx']),'Use a clean folder to rebuild.')
load_system('simulink');new_system(m)
set_param(m,'Solver','FixedStepDiscrete','FixedStep','50e-6','StopTime','1.99995','ReturnWorkspaceOutputs','on','SaveOutput','off')
put('Sources/Digital Clock','Time',[30 160 80 195],'SampleTime','50e-6');
chart('Weather',[165 140 310 220],fileread('weather_profile.m'));
wire('Time',1,'Weather',1)
names={'Perturb and Observe','Incremental Conductance'};keys={'PO','INC'};
for j=1:2
 y=(j-1)*255+35;n=names{j};key=keys{j};
 chart(n,[460 y 665 y+130],[fileread('tracker_step.m') newline fileread('pv_current.m')]);
 put('Sources/Constant',[key ' mode'],[340 y+115 380 y+145],'Value',num2str(j))
 put('Sinks/To Workspace',[key ' data'],[755 y+48 865 y+80],'VariableName',key,'SaveFormat','Timeseries','MaxDataPoints','inf')
 wire('Time',1,n,1);wire('Weather',1,n,2);wire('Weather',2,n,3);
 wire([key ' mode'],1,n,4);wire(n,1,[key ' data'],1)
end
save_system(m)
function put(lib,n,p,varargin)
add_block(['simulink/' lib],[m '/' n],'Position',p,varargin{:});
end
function chart(n,p,s)
put('User-Defined Functions/MATLAB Function',n,p)
ch=find(sfroot,'-isa','Stateflow.EMChart','Path',[m '/' n]);ch.Script=s;
end
function wire(a,i,b,j)
add_line(m,[a '/' num2str(i)],[b '/' num2str(j)],'autorouting','on')
end
end
