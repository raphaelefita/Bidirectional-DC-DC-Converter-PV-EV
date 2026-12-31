function results=energy_split
% Dynamic window includes startup and the first 400 ms of each stage.
S=readtable('MPPT_metrics.csv','ReadRowNames',true);
sun=[1000 600 800 1000];temp=[25 25 45 65];power=zeros(4,1);
for k=1:4,[~,~,power(k)]=pv_peak(sun(k),temp(k));end
avail=sum(power)*.1/3600;
tail=S{:,4:7}*power*.1/360000;
early=S.Captured_Wh-tail;
results=array2table([early 100*early./(S.Available_Wh-avail) tail 100*tail/avail],...
 'VariableNames',{'First400ms_Wh','First400ms_pct','Last100ms_Wh','Last100ms_pct'},'RowNames',S.Properties.RowNames);
disp(results);writetable(results,'Energy_split.csv','WriteRowNames',true)
end
