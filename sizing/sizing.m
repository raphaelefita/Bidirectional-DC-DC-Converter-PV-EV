function sizing
% Discrete sizing of parallel pack branches and whole 10-module strings
D=readtable('Profile.csv');profile=[D.PotentialPVbus_W D.Demand_W];
assert(height(D)==1440 && abs(sum(profile(:,2))/60000-186.5)<1e-8);
cols={'PV_kWp','Packs','Battery_kWh','UsableNom_kWh','Demand_kWh','PVavailable_kWh','PVused_kWh','Curtailed_kWh','PVuse_pct','Served_kWh','Shed_kWh','Served_pct','EnergyShortfall_pct','Shed_minutes','TimeShortfall_pct','Initial_SOC','Final_SOC','Min_SOC','Max_SOC','Discharge_kWh','Charge_kWh','MaxDischarge_A','MaxCharge_A','ClosureIterations'};
cases=[1 1;.8 1;1 1.1;.8 1.1];names={'Base','LessSun','MoreLoad','Combined'};
pair=[(20:5:40)' (1:5)'];[p,b]=ndgrid(20:4:48,1:10);pair=[pair;p(:) b(:)];
rows=zeros(length(pair),length(cols),4);Zs=cell(size(pair,1),4);
for h=1:4
 for k=1:length(pair)
  [rows(k,:,h),Zs{k,h}]=cycle_day(profile,pair(k,1),pair(k,2),cases(h,1),cases(h,2));
 end
 fprintf('Scenario %s complete\n',names{h})
end
A=array2table(rows(1:5,:,1),'VariableNames',cols,'RowNames',{'A','B','C','D','E'});
disp(A(:,[1 3 8 11 12 14 16 17]));writetable(A,'Five_designs.csv','WriteRowNames',true)
assert(abs(A.Served_kWh(1)-96.02099538)<1e-5)
allrows=table;
for h=1:4
 S=array2table(rows(6:end,:,h),'VariableNames',cols);S.Scenario=repmat(names(h),height(S),1);allrows=[allrows;S];
end
writetable(allrows,'Design_grid.csv')
Q=rows(6:end,:,:);scores=[Q(:,12,1)>=99 Q(:,11,1)==0 min(Q(:,12,:),[],3)>=99 max(Q(:,11,:),[],3)==0];
labels={'Base99','BaseNoShed','All99','AllNoShed'};IDs=zeros(4,1);
% Cost-free ranking: first minimize strings, then minimize packs.
cost=11*Q(:,1,1)/4+Q(:,2,1);method='Enumeration';
for q=1:4
 candidates=find(scores(:,q));assert(~isempty(candidates))
 [~,k]=min(cost(candidates));IDs(q)=candidates(k);
 try
   op=optimoptions('intlinprog','Display','off');
   [x,~,flag]=intlinprog(cost,1:length(cost),[],[],ones(1,length(cost)),1,zeros(size(cost)),double(scores(:,q)),op);
   assert(flag>0 && x(IDs(q))>.99);method='Enumeration + intlinprog';
 catch ex
   fprintf('Solver check unavailable: %s\n',ex.message);
 end
end
disp(method);B=array2table(Q(IDs,:,1),'VariableNames',cols,'RowNames',labels);
B.WorstServed_pct=min(Q(IDs,12,:),[],3);B.Strings=B.PV_kWp/4;B.Modules=10*B.Strings;B.Cells=1660*B.Packs;
disp(B(:,[1 3 11 12 14 25]));writetable(B,'Selections.csv','WriteRowNames',true)
for k=1:4
 i=IDs(k)+5;
 for h=[1 4]
  trace=array2table([D.Hour Zs{i,h}],'VariableNames',{'Hour','Available_W','Demand_W','Battery_W','Served_W','Shed_W','Curtailed_W','SOC_end_pct','Current_A'});
  writetable(trace,[labels{k} '_' names{h} '.csv']);
 end
end
save('results.mat','rows','Zs','pair','IDs','names','labels','method');
end
