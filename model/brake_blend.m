function brake_blend
% Quasi-static splitting of wheel braking power associated with regen.
load drive.mat speed t
D=readtable('BrakeIntervals.csv');V=interp1(t,speed,D.End_s-.005);
assert(all(V>1),'Low speed braking requires a different force model.')
E=[];
for eta=[.85 .90 .95]
 wheel=D.MotorRegen_kW/eta;
 electric=D.DCaccepted_kW/.97/eta;
 friction=D.BrakeEquivalent_kW/eta;
 assert(max(abs(wheel-electric-friction))<1e-7)
 F=1000*friction./V;
 E(end+1,:)=[eta sum(friction)*.01/3.6 max(friction) max(F) min(V)];
 if eta==.90
  Z=table(D.End_s,V,wheel,electric,friction,F,'VariableNames',{'End_s','Speed_mps','Requested_kW','ElectricBrake_kW','Friction_kW','Friction_N'});
  writetable(Z,'WheelBlend.csv')
 end
end
S=array2table(E,'VariableNames',{'WheelToMotorElectricalEfficiency','Friction_Wh','Max10msFriction_kW','Max10msForce_N','MinSpeed_mps'});
disp(S);writetable(S,'BrakeSensitivity.csv')
end
