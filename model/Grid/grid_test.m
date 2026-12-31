function weather=grid_test(t,scenario)
% [sun W/m2; cell degC; load request W]. Six 200 ms intervals.
k=min(6,1+floor((t+1e-10)/.2));
if scenario==1
 G=[1000 1000 1000 400 0 800];T=[25 25 25 25 25 45];P=[10000 19937 25000 25000 15000 5000];
elseif scenario==2
 G=[1000 1000 1000 1000 600 600];T=25*ones(1,6);P=[5000 10000 5000 25000 25000 18000];
else
 G=[0 0 200 1000 1000 800];T=25*ones(1,6);P=[15000 25000 20000 5000 5000 10000];
end
weather=[G(k);T(k);P(k)];
end
