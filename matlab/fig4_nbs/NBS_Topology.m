clc;clear
% cd(study_path('Result/Network_result/43/FC/NBSimformation'));
% nbs_result = load('anova_NT.mat');
% nbs_result = nbs_result.nbs.NBS;
% adj=nbs_result.con_mat{1}+nbs_result.con_mat{1}';
% dlmwrite('adj_anova_NT.txt',full(adj),'delimiter',' ','precision','%d');
%
% adj=load('adj_anova_NT.txt');
adj = load(study_path('result/Network_result/43/NBS/group_dif_reorganization/Edge_ComnetMat.mat'));
adj = adj.Comnet;
adj = adj{2};
adj(adj~=0)=1;
%% caculate the sum of NBS selected FCs strenths between two groups
cd(study_path('GPPI/43/43con3sym'));
load matrices.mat
con3=roi_stats_matrix;

cd(study_path('GPPI/43/43con4sym'));
load matrices.mat
con4=roi_stats_matrix;
%% ROI
con3_nbs_each_nodel = cell(6,1);
con4_nbs_each_nodel = cell(6,1);

for i=1:59
    temp = con3(:,:,i);
    temp(find(adj == 0))=0;
    [con3_nbs(i,1),con3_nbs_each_nodel{1}(i,:)] = gretna_node_degree_weight(abs(temp));
    [con3_nbs(i,2),con3_nbs_each_nodel{2}(i,:)] = gretna_node_global_efficiency_weight(abs(temp));
    [con3_nbs(i,3),con3_nbs_each_nodel{3}(i,:)] = gretna_node_local_efficiency_weight(abs(temp));
    [con3_nbs(i,4),con3_nbs_each_nodel{4}(i,:)] = gretna_node_shortestpathlength_weight(abs(temp));
    [con3_nbs(i,5),con3_nbs_each_nodel{5}(i,:)] = gretna_node_clustcoeff_weight(abs(temp),1);
    [con3_nbs(i,6),con3_nbs_each_nodel{6}(i,:,:)] = gretna_edge_betweenness_weight(abs(temp));
end

for i=1:59
    temp = con4(:,:,i);
    temp(find(adj == 0))=0;
    [con4_nbs(i,1),con4_nbs_each_nodel{1}(i,:)] = gretna_node_degree_weight(abs(temp));
    [con4_nbs(i,2),con4_nbs_each_nodel{2}(i,:)] = gretna_node_global_efficiency_weight(abs(temp));
    [con4_nbs(i,3),con4_nbs_each_nodel{3}(i,:)] = gretna_node_local_efficiency_weight(abs(temp));
    [con4_nbs(i,4),con4_nbs_each_nodel{4}(i,:)] = gretna_node_shortestpathlength_weight(abs(temp));
    [con4_nbs(i,5),con4_nbs_each_nodel{5}(i,:)] = gretna_node_clustcoeff_weight(abs(temp),1);
    [con4_nbs(i,6),con3_nbs_each_nodel{6}(i,:,:)] = gretna_edge_betweenness_weight(abs(temp));
end

nbs = con3_nbs-con4_nbs;
nbs = zscore(nbs);
cd(study_path('GPPI'));
stress=importdata("sublist_stressgroup.txt");
control=importdata("sublist_controlgroup.txt");

nbs_control = nbs(control,:);
nbs_stress = nbs(stress,:);

cd(study_path('Code'));
save('NBS_topology_nodel_level_con3.mat','con3_nbs_each_nodel')
save('NBS_topology_nodel_level_con4.mat','con4_nbs_each_nodel')

%% ANOVA;
for i=1:size(con3_nbs,2)
    [h1,p1,ci1,stats1]=ttest2(nbs_control(:,i),nbs_stress(:,i));
    group1=nbs_control(:,i);
    group2=nbs_stress(:,i);

    M1 = mean(group1);
    M2 = mean(group2);

    % Compute standard deviation
    SD1 = std(group1);
    SD2 = std(group2);

    % Compute pooled standard deviation
    n1 = length(group1);
    n2 = length(group2);
    SD_pooled = sqrt(((n1 - 1) * SD1^2 + (n2 - 1) * SD2^2) / (n1 + n2 - 2));

    % Compute Cohen's d
    d = (M1 - M2) / SD_pooled;
    dlist(i)=d;
    tlist(i)=[stats1.tstat];
    plist(i)=[p1];
end

%% Bar graph

meanData = cat(2,mean(nbs_control)',mean(nbs_stress)');

DataA = nbs_control';
DataB = nbs_stress';


CList = [152, 215, 184; 247, 152, 150]./255;
CList = CList([1,2],:);

% X-axis labels
NameList = {'Degree','Eglob','Eloc','SP','CC','Mean edge betweenness'};

hold on
% Plot bars ---------------------------------------------------------------
barHdl = bar(meanData,'EdgeColor','none','FaceAlpha',1,'BarWidth',0.8);
% Set the color palette
barHdl(1).FaceColor = CList(1,:);
barHdl(2).FaceColor = CList(2,:);

errorbar(barHdl(1).XEndPoints,meanData(:,1),std(DataA,0,2),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k','CapSize',5)
errorbar(barHdl(2).XEndPoints,meanData(:,2),std(DataB,0,2),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k','CapSize',5)


XA = barHdl(1).XEndPoints.'*ones(1,size(DataA,2));
scatter(XA(:),DataA(:),30,'filled','o','MarkerEdgeColor','k','LineWidth',.1,...
    'CData',CList(1,:),'XJitter','rand','XJitterWidth',0.09,'MarkerFaceAlpha',0.7)
XB = barHdl(2).XEndPoints.'*ones(1,size(DataB,2));
scatter(XB(:),DataB(:),30,'filled','o','MarkerEdgeColor','k','LineWidth',.1,...
    'CData',CList(2,:),'XJitter','rand','XJitterWidth',0.09,'MarkerFaceAlpha',0.7)



ax = gca;
ax.XTick = 1:length(barHdl(1).XEndPoints);
ax.XTickLabel = NameList(:);


ax.YLabel.String = '';
ax.YLabel.FontSize = 15;
ax1.YLabel.Position = [5 1.4 -1];
% ax.LineWidth = 1.5;
ax.TickDir = 'out';
ax.YLim = [-4,3];
ax.LineWidth = 1.5;
ylabel('Change in z-score form Remote to Recent','Fontname','Cambria','FontSize',16)
% ax.YLim = [-4,3];
ax.LineWidth = 1.5;
set(gca, 'Box', 'off', ...                                         % Box
    'XGrid', 'off', 'YGrid', 'on', ...                        % Grid
    'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
    'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
    'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
set(gca,'FontSize',14,'Fontname','Cambria','FontWeight','bold');

% cd(study_path('pictures'));
% saveas(gca,'NBS.jpg')
%%
% [beh,head,beh_raw]=xlsread(study_path('Result/Behavior_result/SPSSdata/behavior_ allscale - 59new.xlsx'));
% beh_target = cell2mat(beh_raw(2:end,43));
% beh_stress = beh_target(1:39);
% beh_control  = beh_target(40:59);
%
% nbs_control = con3_control-con4_control;
% nbs_stress = con3_stress-con4_stress;
%
%
% [r1,p1]=corr(nbs_control,beh_control);
% [r2,p2]=corr(nbs_stress,beh_stress);
%
% disp([r1,p1,r2,p2])

%% scatter plot
% close;
% x=nbs_stress;
% y=beh_stress;
% scatter(x, y);
% % Fit a straight line
% p = polyfit(x, y, 1);
% slope = p(1);
% intercept = p(2);
% fprintf('slope is %f，intercept is %f\n', slope, intercept);
% % Plot the fitted line
% hold on
% plot(x, polyval(p, x));
% hold off
%
% cd(study_path('pictures'));
% saveas(gca,'NBS_BC_corr_SSremote.png')
