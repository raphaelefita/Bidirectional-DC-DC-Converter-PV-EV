function V=pack_ocv(soc)
% Assumed cell OCV curve, NOT characterization data. SOC in percent.
V=83*interp1([0 10 20 40 50 60 80 90 100], ...
    [2.50 3.25 3.40 3.55 3.60 3.70 3.90 4.05 4.20],min(100,max(0,soc)));
end
