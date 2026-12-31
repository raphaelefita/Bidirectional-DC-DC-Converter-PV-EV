function [G,T]=weather_profile(t)
k=min(4,1+floor((t+1e-9)/.5));sun=[1000 600 800 1000];cellC=[25 25 45 65];
G=sun(k);T=cellC(k);
end
