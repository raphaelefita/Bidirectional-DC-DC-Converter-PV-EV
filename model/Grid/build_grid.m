function build_grid
m='Solar_Battery_Grid';assert(~isfile([m '.slx']) && ~bdIsLoaded(m),'Use a fresh folder to regenerate.')
load_system('simulink');new_system(m);
set_param(m,'Solver','FixedStepDiscrete','FixedStep','50e-6','StopTime','1.19995','ReturnWorkspaceOutputs','on','SaveOutput','off');
put('Sources/Digital Clock','Time',[40 80 100 110],'SampleTime','50e-6');
put('Sources/Constant','Scenario',[40 170 100 205],'Value','1');
chart('Weather and demand',[175 100 340 205],{'grid_test'});
chart('PV tracker and curtailment',[450 40 665 165],{'solar_control','pv_current'});
chart('Battery PI and load shedding',[450 245 665 380],{'dispatch','pack_pi','pack_ocv'});
chart('Power stages and shared DC bus',[820 75 1060 365],{'grid_plant','pv_current','pack_ocv'});
put('Discrete/Unit Delay','Electrical states',[815 480 955 525],'SampleTime','50e-6','InitialCondition','[308;0;0;400;60]','Orientation','left');
put('Sinks/To Workspace','Grid data',[1140 245 1255 285],'VariableName','gridLog','SaveFormat','Timeseries','MaxDataPoints','inf');
w='Weather and demand';pv='PV tracker and curtailment';bat='Battery PI and load shedding';g='Power stages and shared DC bus';x='Electrical states';
wire('Time',1,w,1);wire('Scenario',1,w,2);wire('Time',1,pv,1);
wire(w,1,pv,3);wire(w,1,bat,2);wire(w,1,g,2);
wire(pv,1,bat,3);wire(pv,1,g,3);wire(pv,2,g,7);
for n=1:3,wire(bat,n,g,n+3);end
wire(g,1,x,1);wire(x,1,pv,2);wire(x,1,bat,1);wire(x,1,g,1);
wire(g,2,'Grid data',1);
save_system(m)
function put(lib,n,pos,varargin)
add_block(['simulink/' lib],[m '/' n],'Position',pos,varargin{:});
end
function chart(n,pos,files)
put('User-Defined Functions/MATLAB Function',n,pos)
ch=find(sfroot,'-isa','Stateflow.EMChart','Path',[m '/' n]);s='';
for a=1:length(files),s=[s fileread([files{a} '.m']) newline];end
ch.Script=s;
end
function wire(a,i,b,j)
add_line(m,[a '/' num2str(i)],[b '/' num2str(j)],'autorouting','on')
end
end
