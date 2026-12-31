function [metrics,Z]=cycle_day(profile,pv,packs,solarFactor,loadFactor)
% Repeat synthetic 24 h input. Solve end SOC = start SOC independently per design.
p=profile(:,1)*pv/20*solarFactor;d=profile(:,2)*loadFactor;
R=.050+.05312/packs;start=20;lo=20;hi=90;
for n=1:52
    Z=dispatch_day(p,d,start,R,packs);
    residual=Z(end,7)-start;
    if abs(residual)<1e-8,break;end
    if residual>0,lo=start;else,hi=start;end
    if n<=3,start=Z(end,7);else,start=(lo+hi)/2;end
end
assert(abs(residual)<1e-8,'SOC closure failed');
assert(min(Z(:,7))>=20-1e-8 && max(Z(:,7))<=90+1e-8)
assert(max(abs(Z(:,1)+Z(:,3)-Z(:,4)-Z(:,6)))<1e-6)
E=@(x)sum(x)/60000;
shed=E(Z(:,5));curt=E(Z(:,6));demand=E(d);pot=E(p);
if shed<1e-8,shed=0;end
if curt<1e-8,curt=0;end
minutes=sum(Z(:,5)>1);
metrics=[pv packs 29.88*packs 20.916*packs demand pot pot-curt curt 100*(1-curt/pot) demand-shed shed 100*(1-shed/demand) 100*shed/demand minutes 100*minutes/1440 start Z(end,7) min(Z(:,7)) max(Z(:,7)) E(max(0,Z(:,3))) E(max(0,-Z(:,3))) max(Z(:,8)) -min(Z(:,8)) n];
end

function Z=dispatch_day(p,d,s,R,packs)
Z=zeros(1440,8);
for j=1:1440
 % Piecewise linear OCV over the permitted 20-90% range from Phase 5.
 if s<40,v=3.4+.0075*(s-20);
 elseif s<50,v=3.55+.005*(s-40);
 elseif s<80,v=3.60+.01*(s-50);
 else,v=3.9+.015*(s-80);end
 e=83*v;gap=d(j)-p(j);
 i=2*gap/(e+sqrt(e*e-4*R*gap));
 i=min(180,min((s-20)*60*packs,max(-100,max((s-90)*60*packs,i))));
 b=(e-R*i)*i;s=s-i/(60*packs);
 lost=max(0,gap-b);curtail=max(0,b-gap);
 Z(j,:)=[p(j) d(j) b d(j)-lost lost curtail s i];
end
end
