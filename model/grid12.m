function summary=grid12
root=fileparts(mfilename('fullpath'));before=pwd;restore=onCleanup(@()cd(before));
cd(fullfile(root,'Grid'))
Y=[];
for k=1:3
 A=grid_reference(k);
 Y(k,:)=[min(A(:,7)) max(A(:,7)) min(A(:,8)) max(A(:,8)) sum(A(:,3)-A(:,13))*50e-6/3600];
end
summary=array2table(Y,'VariableNames',{'Min_V','Max_V','MinSOC','MaxSOC','Unserved_Wh'},'RowNames',{'Normal','Upper','Lower'});
assert(all(Y(:,1)>=392 & Y(:,2)<=408 & Y(:,3)>=20 & Y(:,4)<=90))
disp(summary);writetable(summary,fullfile(root,'Grid12.csv'),'WriteRowNames',true)
end
