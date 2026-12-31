function check_trackers
out=sim('PV_Trackers');S=readtable('MPPT_trace.csv');
a=squeeze(out.PO.Data);b=squeeze(out.INC.Data);
assert(size(a,2)==40000 && size(b,2)==40000)
Y=[a(:,1:20:end)' b(:,1:20:end)'];err=max(abs(Y-S{:,6:11}),[],1);
disp(err);assert(max(err)<1e-3)
end
