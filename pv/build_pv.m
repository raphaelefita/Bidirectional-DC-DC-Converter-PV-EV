function build_pv
% Physical open-loop test. Ideal complementary drive, no dead time.
m='PV_Boost';
assert(~bdIsLoaded(m) && ~isfile([m '.slx']),'Choose a clean folder before rebuilding.')
load_system('fl_lib');load_system('ee_lib');load_system('nesl_utility');new_system(m)
set_param(m,'Solver','ode23t','StopTime','0.050','MaxStep','5e-7','RelTol','1e-5','ReturnWorkspaceOutputs','on')
e='fl_lib/Electrical/Electrical Elements/';
fet=sprintf('ee_lib/Semiconductors &\nConverters/MOSFET\n(Ideal,\nSwitching)');
sps=sprintf('nesl_utility/Simulink-PS\nConverter');
pss=sprintf('nesl_utility/PS-Simulink\nConverter');
src=put('fl_lib/Electrical/Electrical Sources/Controlled Current Source','PV array',[-220 260 -160 330]);
cap=put([e 'Capacitor'],'PV capacitance',[30 255 80 335],'Orientation','down','c','470e-6','vc','308','vc_specify','on');
vs=put('fl_lib/Electrical/Electrical Sensors/Voltage Sensor','Array voltage',[-105 255 -55 335]);
ps=put(pss,'PV volts',[-30 430 10 455]);
vslog=put('simulink/Sinks/To Workspace','Array V',[120 440 205 470],'VariableName','pvV','SaveFormat','Timeseries','MaxDataPoints','inf');
delay=put('simulink/Continuous/Transport Delay','Feedback lag',[-90 535 -30 565],'DelayTime','1e-6','InitialOutput','308','Orientation','left');
irr=put('simulink/Sources/Step','Irradiance',[-780 265 -710 295],'Time','.020','Before','1000','After','600');
temp=put('simulink/Sources/Constant','Cell temperature',[-780 350 -710 380],'Value','25');
put('simulink/User-Defined Functions/MATLAB Function','Single diode',[-590 200 -435 380]);
ch=find(sfroot,'-isa','Stateflow.EMChart','Path',[m '/Single diode']);ch.Script=fileread('pv_current.m');
pv=get_param([m '/Single diode'],'PortHandles');ic=put(sps,'Photocurrent',[-315 280 -280 305]);
ilog=put('simulink/Sinks/To Workspace','Array A',[-375 180 -290 210],'VariableName','pvA','SaveFormat','Timeseries','MaxDataPoints','inf');
link(irr.Outport,pv.Inport(2));link(temp.Outport,pv.Inport(3));link(pv.Outport,ic.Inport,ilog.Inport);link(ic.RConn,src.RConn(1));
link(vs.RConn(1),ps.LConn);link(ps.Outport,vslog.Inport,delay.Inport);link(delay.Outport,pv.Inport(1));
a=put('fl_lib/Electrical/Electrical Sensors/Current Sensor','Current',[185 175 235 225]);
l=put([e 'Inductor'],'Inductor',[300 180 365 220],'l','470e-6','r','0.015','i_L','61','i_L_specify','on');
u=put(fet,'Upper MOSFET',[525 80 590 160],'Rds','0.001','Vth','0.5');
b=put(fet,'Lower MOSFET',[525 260 590 340],'Rds','0.001','Vth','0.5');
c=put('fl_lib/Electrical/Electrical Sensors/Current Sensor','Bus current',[690 60 740 110]);
r=put('fl_lib/Electrical/Electrical Sources/DC Voltage Source','Stiff bus',[790 180 835 240],'v0','400');
bi=put(pss,'Bus amperes',[810 40 840 64]);
bo=put('simulink/Sinks/To Workspace','Bus current log',[900 35 1010 65],'VariableName','busA','SaveFormat','Timeseries','MaxDataPoints','inf');
v=put('fl_lib/Electrical/Electrical Sensors/Voltage Sensor','Voltage',[900 165 955 235]);
g=put([e 'Electrical Reference'],'Reference',[570 420 610 455]);
solver=put(sprintf('nesl_utility/Solver\nConfiguration'),'Solver',[315 365 380 410]);
p=put('simulink/Sources/Pulse Generator','Boost PWM',[15 70 95 105],'Period','50e-6','PulseWidth','23.26');
neg=put('simulink/Math Operations/Gain','Negate',[175 70 210 100],'Gain','-1');
inv=put('simulink/Math Operations/Bias','Complement',[250 65 300 105],'Bias','1');
h=put(sps,'High drive',[440 108 470 132]);d=put(sps,'Low drive',[440 288 470 312]);
vi=put(pss,'Volts',[1010 180 1040 204]);ai=put(pss,'Amperes',[290 125 320 149]);
vo=put('simulink/Sinks/To Workspace','Voltage log',[1080 175 1180 205],'VariableName','busV','SaveFormat','Timeseries','MaxDataPoints','inf');
ao=put('simulink/Sinks/To Workspace','Current log',[340 120 420 150],'VariableName','indA','SaveFormat','Timeseries','MaxDataPoints','inf');
link(p.Outport,neg.Inport,d.Inport);link(neg.Outport,inv.Inport);link(inv.Outport,h.Inport);
link(h.RConn,u.LConn);link(d.RConn,b.LConn);
link(src.LConn,cap.LConn,vs.LConn,a.LConn);link(a.RConn(2),l.LConn);
link(l.RConn,u.RConn(2),b.RConn(1));
link(u.RConn(1),c.LConn,v.LConn);link(c.RConn(2),r.LConn);
link(c.RConn(1),bi.LConn);link(bi.Outport,bo.Inport);
link(src.RConn(2),cap.RConn,vs.RConn(2),b.RConn(2),r.RConn,v.RConn(2),g.LConn,solver.RConn);
link(a.RConn(1),ai.LConn);link(v.RConn(1),vi.LConn);
link(ai.Outport,ao.Inport);link(vi.Outport,vo.Inport);
save_system(m);
function ph=put(lib,n,pos,varargin)
bh=add_block(lib,[m '/' n],'Position',pos,varargin{:});
ph=get_param(bh,'PortHandles');
end
function link(from,varargin)
for jj=1:numel(varargin),add_line(m,from,varargin{jj},'autorouting','on');end
end
end




