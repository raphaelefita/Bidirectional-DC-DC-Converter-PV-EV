function I=pv_current(V,G,T)
% Array voltage (V), irradiance (W/m^2), cell temperature (deg C).
% 10 series x 5 parallel. Uniform illumination, first quadrant.
% Effective thermal voltage at STC assumed 1.50 V. Other parameters
% fitted from Isc, Voc, Imp, Vmp and zero slope of P at the MPP.
rs=.11130225845671;rp=148.8416045721;
a=1.5*(T+273.15)/298.15;
s=13.85*(1+.0005*(T-25));o=36.8*(1-.0026*(T-25));
io=(s-(o-s*rs)/rp)/(exp(o/a)-exp(s*rs/a));
sun=max(0,G)/1000;
il=sun*(s+io*expm1(s*rs/a)+s*rs/rp);
v=max(0,V)/10;
i=il+zeros(size(v));
for k=1:10
 y=(v+i*rs)/a;f=il-io*expm1(y)-(v+i*rs)*sun/rp-i;
 i=i+f./(1+rs*(io*exp(y)/a+sun/rp));
end
I=5*max(i,0);
end
