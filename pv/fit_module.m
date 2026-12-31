function result=fit_module
% Eliminate light current with the short-circuit equation.
% At each trial Rs solve two linear equations for I0 and 1/Rsh.
% Match differential conductance at maximum power by bisection.
s=13.85;o=36.8;v=30.8;i=12.99;a=1.5;lo=0;hi=.3;
for n=1:60
 rs=(lo+hi)/2;x=s*rs;b=v+i*rs;
 q=[exp(o/a)-exp(x/a) o-x;exp(b/a)-exp(x/a) b-x]\[s;s-i];
 m=q(1)*exp(b/a)/a+q(2);
 if m/(1+rs*m)>i/v,hi=rs;else,lo=rs;end
end
result=table(rs,1/q(2),a,q(1),s+q(1)*expm1(x/a)+x*q(2),'VariableNames',{'Rs_ohm','Rsh_ohm','a_V','I0_A','IL_A'});
disp(result);writetable(result,'Module_fit.csv');
assert(abs(rs-.11130225845671)<1e-6 && abs(1/q(2)-148.8416045721)<.001)
end
