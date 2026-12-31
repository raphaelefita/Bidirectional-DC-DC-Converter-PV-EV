function [lo,hi,loadA,dumpA,brakeW]=manage(soc,req,vbus)
persistent prev
if isempty(prev),prev=0;end
E=pack_ocv(soc);
[power,lo,hi]=supervise(E,soc,400*req,vbus,prev);
prev=power;
loadA=power/max(vbus,200);
dumpA=shunt(vbus);
% Unaccepted motor electrical regen equivalent, not wheel power.
brakeW=max(0,min(0,power)-min(0,400*req))/.97;
end
