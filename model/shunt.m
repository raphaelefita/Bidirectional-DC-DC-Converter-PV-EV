function a=shunt(v)
% Averaged 8 ohm braking resistor, duty limited to 0..1.
a=min(max(0,v)/8,10*max(0,v-402.5));
end
